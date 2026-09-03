import 'dart:convert';

import 'package:closeeye_family/auth/api/auth_api.dart';
import 'package:closeeye_family/auth/api/dest.dart';
import 'package:closeeye_family/auth/api/http_auth_api.dart';
import 'package:closeeye_family/auth/api/session.dart';
import 'package:closeeye_family/auth/api/vault.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _session({String access = 'a1', String refresh = 'r1', int ttl = 900}) =>
    jsonEncode(<String, dynamic>{
      'user': <String, dynamic>{
        'id': 'u1',
        'name': 'Sarah Menon',
        'email': null,
        'phone': '+919876543210',
      },
      'access': access,
      'refresh': refresh,
      'expiresIn': ttl,
    });

HttpAuthApi _api(MockClient client, {Vault? vault}) => HttpAuthApi(
  base: Uri.parse('http://test.local'),
  vault: vault ?? MemoryVault(),
  client: client,
);

void main() {
  const Dest phone = Dest.sms(dial: '+91', value: '9876543210');

  test('sends the number and dial code apart, as the server expects', () async {
    late Map<String, dynamic> body;
    final HttpAuthApi api = _api(
      MockClient((http.Request r) async {
        body = jsonDecode(r.body) as Map<String, dynamic>;
        return http.Response('{"sent":true}', 200);
      }),
    );

    await api.sendCode(phone);
    expect(body, <String, dynamic>{
      'channel': 'sms',
      'dial': '+91',
      'phone': '9876543210',
    });
  });

  test('keeps the session it is given', () async {
    final Vault vault = MemoryVault();
    final HttpAuthApi api = _api(
      MockClient((_) async => http.Response(_session(), 200)),
      vault: vault,
    );

    final Session got = await api.checkCode(phone, '482913');
    expect(got.account.phone, '+919876543210');
    expect((await vault.read())?.access, 'a1');
  });

  test('repeats what the server said went wrong', () async {
    final HttpAuthApi api = _api(
      MockClient(
        (_) async => http.Response(
          '{"error":"bad_code","message":"That code doesn\'t match"}',
          400,
        ),
      ),
    );

    await expectLater(
      api.checkCode(phone, '000000'),
      throwsA(
        isA<AuthFailure>()
            .having((AuthFailure e) => e.code, 'code', 'bad_code')
            .having((AuthFailure e) => e.message, 'message', contains('match')),
      ),
    );
  });

  test('says something a person can read when the server is unreachable', () async {
    final HttpAuthApi api = _api(
      MockClient((_) async => throw const _NoNetwork()),
    );
    await expectLater(api.sendCode(phone), throwsA(isA<Object>()));
  });

  test('renews a session that went stale rather than losing it', () async {
    final Vault vault = MemoryVault();
    await vault.save(
      Session(
        account: const Account(id: 'u1'),
        access: 'old',
        refresh: 'r1',
        expiry: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
    );

    final List<String> hit = <String>[];
    final HttpAuthApi api = _api(
      MockClient((http.Request r) async {
        hit.add(r.url.path);
        return http.Response(_session(access: 'fresh', refresh: 'r2'), 200);
      }),
      vault: vault,
    );

    final Session? got = await api.restore();
    expect(hit, <String>['/auth/refresh']);
    expect(got?.access, 'fresh');
    expect((await vault.read())?.refresh, 'r2', reason: 'the new one is kept');
  });

  test('leaves a live session alone', () async {
    final Vault vault = MemoryVault();
    await vault.save(
      Session(
        account: const Account(id: 'u1'),
        access: 'good',
        refresh: 'r1',
        expiry: DateTime.now().add(const Duration(minutes: 10)),
      ),
    );

    final HttpAuthApi api = _api(
      MockClient((_) async => throw StateError('should not have asked')),
      vault: vault,
    );
    expect((await api.restore())?.access, 'good');
  });

  test('forgets a session the server will not renew', () async {
    final Vault vault = MemoryVault();
    await vault.save(
      Session(
        account: const Account(id: 'u1'),
        access: 'old',
        refresh: 'stolen',
        expiry: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
    );

    final HttpAuthApi api = _api(
      MockClient((_) async => http.Response('{"error":"token_reuse"}', 401)),
      vault: vault,
    );

    expect(await api.restore(), isNull);
    expect(await vault.read(), isNull, reason: 'a dead session is not kept');
  });

  test('keeps the tokens when the server simply cannot be reached', () async {
    final Vault vault = MemoryVault();
    await vault.save(
      Session(
        account: const Account(id: 'u1'),
        access: 'old',
        refresh: 'r1',
        expiry: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
    );

    final HttpAuthApi api = _api(
      MockClient((_) async => throw http.ClientException('no route to host')),
      vault: vault,
    );

    await expectLater(
      api.restore(),
      throwsA(
        isA<AuthFailure>()
            .having((AuthFailure e) => e.code, 'code', 'offline')
            .having((AuthFailure e) => e.rejected, 'rejected', isFalse),
      ),
      reason: 'not knowing is different from being signed out',
    );
    expect(
      await vault.read(),
      isNotNull,
      reason: 'a tunnel must not sign someone out for good',
    );
  });

  test('keeps the tokens when the server is briefly broken', () async {
    final Vault vault = MemoryVault();
    await vault.save(
      Session(
        account: const Account(id: 'u1'),
        access: 'old',
        refresh: 'r1',
        expiry: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
    );

    final HttpAuthApi api = _api(
      MockClient((_) async => http.Response('{"error":"server_error"}', 500)),
      vault: vault,
    );

    await expectLater(api.restore(), throwsA(isA<AuthFailure>()));
    expect(await vault.read(), isNotNull);
  });

  test('renews once and retries when a request meets a 401', () async {
    final Vault vault = MemoryVault();
    await vault.save(
      Session(
        account: const Account(id: 'u1'),
        access: 'stale',
        refresh: 'r1',
        expiry: DateTime.now().add(const Duration(minutes: 10)),
      ),
    );

    final List<String> trail = <String>[];
    final HttpAuthApi api = _api(
      MockClient((http.Request r) async {
        final String seen = r.headers['authorization'] ?? '';
        trail.add('${r.url.path} $seen');
        if (r.url.path == '/auth/refresh') {
          return http.Response(_session(access: 'fresh', refresh: 'r2'), 200);
        }
        return seen == 'Bearer stale'
            ? http.Response('{"error":"unauthorized"}', 401)
            : http.Response('{"user":{"id":"u1"}}', 200);
      }),
      vault: vault,
    );

    final http.Response res = await api.send('GET', '/me');
    expect(res.statusCode, 200);
    expect(trail, <String>[
      '/me Bearer stale',
      '/auth/refresh ',
      '/me Bearer fresh',
    ]);
  });

  test('lets go of the tokens even when sign-out cannot reach the server', () async {
    final Vault vault = MemoryVault();
    await vault.save(
      Session(
        account: const Account(id: 'u1'),
        access: 'a',
        refresh: 'r',
        expiry: DateTime.now().add(const Duration(minutes: 10)),
      ),
    );

    final HttpAuthApi api = _api(
      MockClient((_) async => http.Response('{"error":"server_error"}', 500)),
      vault: vault,
    );

    await api.signOut();
    expect(await vault.read(), isNull);
  });

  test('counts a session as spent a minute before it truly is', () {
    Session at(Duration d) => Session(
      account: const Account(id: 'u1'),
      access: 'a',
      refresh: 'r',
      expiry: DateTime.now().add(d),
    );

    expect(at(const Duration(seconds: 30)).stale, isTrue);
    expect(at(const Duration(minutes: 5)).stale, isFalse);
  });
}

class _NoNetwork implements Exception {
  const _NoNetwork();
}
