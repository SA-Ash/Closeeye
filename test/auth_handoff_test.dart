import 'dart:convert';

import 'package:closeeye_family/auth/api/auth_api.dart';
import 'package:closeeye_family/auth/api/auth_scope.dart';
import 'package:closeeye_family/auth/api/fake_auth_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

/// The pattern written down in server/HANDOFF.md, kept honest. If the seam
/// the rest of the team builds against changes shape, this fails before the
/// doc starts lying.
void main() {
  testWidgets('a feature screen reaches its route through AuthScope', (
    WidgetTester t,
  ) async {
    final FakeAuthApi api = FakeAuthApi.signedIn(named: 'Sarah Menon')
      ..answers =
          (String method, String path, Map<String, dynamic>? body) async =>
              http.Response('{"letters":[{"body":"hello"}]}', 200);

    String? seen;

    await t.pumpWidget(
      AuthScope(
        api: api,
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async {
                final AuthApi api = AuthScope.of(context);
                final http.Response res = await api.send('GET', '/letters');
                final Map<String, dynamic> json =
                    jsonDecode(res.body) as Map<String, dynamic>;
                seen = (json['letters'] as List<dynamic>).first['body'] as String;
              },
              child: const Text('load'),
            ),
          ),
        ),
      ),
    );

    await t.tap(find.text('load'));
    await t.pumpAndSettle();
    expect(seen, 'hello');
  });

  test('sending a body passes it through', () async {
    Map<String, dynamic>? got;
    final FakeAuthApi api = FakeAuthApi.signedIn(named: 'Sarah Menon')
      ..answers = (String method, String path, Map<String, dynamic>? body) async {
        got = body;
        return http.Response('{}', 201);
      };

    await api.send('POST', '/letters', body: <String, dynamic>{'body': 'hi'});
    expect(got, <String, dynamic>{'body': 'hi'});
  });

  test('an unauthenticated call is refused before it leaves', () async {
    final FakeAuthApi api = FakeAuthApi();
    await expectLater(api.send('GET', '/letters'), throwsA(isA<AuthFailure>()));
  });

  test('a route with no stub fails loudly rather than looking empty', () async {
    final FakeAuthApi api = FakeAuthApi.signedIn(named: 'Sarah Menon');
    await expectLater(
      api.send('GET', '/letters'),
      throwsA(isA<UnimplementedError>()),
    );
  });
}
