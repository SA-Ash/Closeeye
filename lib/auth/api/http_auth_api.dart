import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../config.dart';
import 'auth_api.dart';
import 'dest.dart';
import 'session.dart';
import 'vault.dart';

class HttpAuthApi implements AuthApi {
  HttpAuthApi({Uri? base, Vault? vault, http.Client? client})
    : _base = base ?? Uri.parse(Backend.base),
      _vault = vault ?? SecureVault(),
      _client = client ?? http.Client();

  final Uri _base;
  final Vault _vault;
  final http.Client _client;

  Session? _live;
  Future<void>? _starting;
  Future<Session?>? _renewing;

  Session? get session => _live;

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final http.Response res;
    try {
      res = await _client
          .post(
            _base.resolve(path),
            headers: const <String, String>{'content-type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const AuthFailure.offline('That took too long. Check your connection.');
    } on SocketException {
      throw const AuthFailure.offline(
        "Can't reach Close Eye. Check your connection.",
      );
    } on http.ClientException {
      throw const AuthFailure.offline(
        "Can't reach Close Eye. Check your connection.",
      );
    }

    final Map<String, dynamic> json = res.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode >= 400) {
      throw AuthFailure(
        json['message'] as String? ?? 'Something went wrong. Try again.',
        code: json['error'] as String? ?? 'server_error',
      );
    }
    return json;
  }

  Future<Session> _keep(Map<String, dynamic> json) async {
    final Session s = Session.fromJson(json);
    _live = s;
    await _vault.save(s);
    return s;
  }

  /// `initialize` may only be called once for the life of the process, so
  /// the first caller's future is what every later caller waits on.
  Future<void> _readyGoogle() {
    return _starting ??= GoogleSignIn.instance.initialize(
      clientId: Backend.googleClientId.isEmpty ? null : Backend.googleClientId,
      serverClientId: Backend.googleServerClientId.isEmpty
          ? null
          : Backend.googleServerClientId,
    );
  }

  @override
  Future<Session> google() async {
    await _readyGoogle();

    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure.cancelled();
      }
      if (kDebugMode) {
        debugPrint('google sign-in failed: ${e.code.name} — ${e.description}');
      }
      throw AuthFailure(
        switch (e.code) {
          GoogleSignInExceptionCode.clientConfigurationError =>
            'Google sign-in is not set up in this build.',
          GoogleSignInExceptionCode.providerConfigurationError =>
            'Google Play services on this device is too old to sign you in.',
          GoogleSignInExceptionCode.uiUnavailable =>
            'Google could not show its sign-in screen.',
          GoogleSignInExceptionCode.userMismatch =>
            'That is a different account from the one being signed in.',
          _ => 'Google sign-in did not finish. Try again.',
        },
        code: 'google_${e.code.name}',
      );
    }

    final String? token = account.authentication.idToken;
    if (token == null) {
      throw const AuthFailure(
        'Google did not return a sign-in token. Try again.',
      );
    }
    return _keep(await _post('/auth/google', <String, dynamic>{'idToken': token}));
  }

  /// Apple gives the person's name only on the very first consent and never
  /// again, so it is sent up alongside the token to be saved the one time it
  /// exists.
  @override
  Future<Session> apple() async {
    final AuthorizationCredentialAppleID cred;
    try {
      cred = await SignInWithApple.getAppleIDCredential(
        scopes: const <AppleIDAuthorizationScopes>[
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const AuthFailure.cancelled();
      }
      throw const AuthFailure('Apple sign-in did not finish. Try again.');
    } on SignInWithAppleException {
      throw const AuthFailure('Apple sign-in is not available here.');
    }

    final String? token = cred.identityToken;
    if (token == null) {
      throw const AuthFailure('Apple did not return a sign-in token.');
    }

    final String name = <String?>[
      cred.givenName,
      cred.familyName,
    ].whereType<String>().join(' ').trim();

    return _keep(
      await _post('/auth/apple', <String, dynamic>{
        'idToken': token,
        if (name.isNotEmpty) 'name': name,
      }),
    );
  }

  @override
  Future<void> sendCode(Dest to) async {
    await _post('/auth/otp/start', to.json);
  }

  @override
  Future<Session> checkCode(Dest to, String code) async {
    return _keep(
      await _post('/auth/otp/verify', <String, dynamic>{...to.json, 'code': code}),
    );
  }

  /// Null means signed out. A thrown [AuthFailure] means the answer is not
  /// known yet — the tokens are still held and the caller should offer to
  /// try again rather than showing a sign-in screen.
  @override
  Future<Session?> restore() async {
    final Session? held = _live ?? await _vault.read();
    if (held == null) return null;
    if (!held.stale) {
      _live = held;
      return held;
    }
    return _renew(held);
  }

  /// One refresh at a time. Rotation means a second concurrent attempt would
  /// present a token the first has already spent, which the server correctly
  /// reads as theft and answers by revoking everything.
  ///
  /// Only a refusal from the server throws the session away. An unreachable
  /// server means the tokens might still be perfectly good, and signing
  /// someone out because their train went into a tunnel is not recoverable —
  /// they would have to find their phone and wait for another code.
  Future<Session?> _renew(Session held) {
    return _renewing ??= () async {
      try {
        return await _keep(
          await _post('/auth/refresh', <String, dynamic>{'refresh': held.refresh}),
        );
      } on AuthFailure catch (e) {
        if (!e.rejected) rethrow;
        await _forget();
        return null;
      } finally {
        _renewing = null;
      }
    }();
  }

  Future<void> _forget() async {
    _live = null;
    await _vault.clear();
  }

  @override
  Future<void> signOut() async {
    final Session? held = _live ?? await _vault.read();
    if (held != null) {
      try {
        await _post('/auth/signout', <String, dynamic>{'refresh': held.refresh});
      } on AuthFailure {
        // The device is leaving either way; a server that cannot be reached
        // must not strand someone in a signed-in state.
      }
    }
    await _forget();
    try {
      await GoogleSignIn.instance.signOut();
    } on Object {
      // Nothing to sign out of if Google was never initialized this run.
    }
  }

  @override
  Future<http.Response> send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    Session? held = await restore();
    if (held == null) throw const AuthFailure('Sign in again to continue.');

    Future<http.Response> fire(String token) {
      final http.Request req = http.Request(method, _base.resolve(path))
        ..headers['authorization'] = 'Bearer $token'
        ..headers['content-type'] = 'application/json';
      if (body != null) req.body = jsonEncode(body);
      return _client.send(req).then(http.Response.fromStream);
    }

    final http.Response first = await fire(held.access);
    if (first.statusCode != 401) return first;

    held = await _renew(held);
    if (held == null) throw const AuthFailure('Sign in again to continue.');
    return fire(held.access);
  }
}
