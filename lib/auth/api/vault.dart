import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'session.dart';

/// Where the tokens live between launches.
abstract interface class Vault {
  Future<void> save(Session s);
  Future<Session?> read();
  Future<void> clear();
}

/// Tokens on the Keychain and the Android Keystore rather than in
/// SharedPreferences, which is plain text on disk and readable on a rooted
/// device.
///
/// `first_unlock_this_device` so a token survives a reboot without the app
/// being opened, but never rides a backup onto a different phone.
class SecureVault implements Vault {
  SecureVault({FlutterSecureStorage? store})
    : _store =
          store ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
            aOptions: AndroidOptions(),
          );

  static const String _key = 'closeeye.session';

  final FlutterSecureStorage _store;

  @override
  Future<void> save(Session s) => _store.write(key: _key, value: _encode(s));

  @override
  Future<Session?> read() async {
    final String? raw = await _store.read(key: _key);
    if (raw == null) return null;
    try {
      return _decode(raw);
    } on Object {
      await clear();
      return null;
    }
  }

  @override
  Future<void> clear() => _store.delete(key: _key);
}

/// Holds the session for as long as the process lives and no longer. Used by
/// tests, which must not reach for a Keychain that is not there.
class MemoryVault implements Vault {
  Session? _held;

  @override
  Future<void> save(Session s) async => _held = s;

  @override
  Future<Session?> read() async => _held;

  @override
  Future<void> clear() async => _held = null;
}

String _encode(Session s) => jsonEncode(<String, dynamic>{
  'access': s.access,
  'refresh': s.refresh,
  'expiry': s.expiry.toIso8601String(),
  'user': <String, dynamic>{
    'id': s.account.id,
    'name': s.account.name,
    'email': s.account.email,
    'phone': s.account.phone,
  },
});

Session _decode(String raw) {
  final Map<String, dynamic> j = jsonDecode(raw) as Map<String, dynamic>;
  return Session(
    account: Account.fromJson(j['user'] as Map<String, dynamic>),
    access: j['access'] as String,
    refresh: j['refresh'] as String,
    expiry: DateTime.parse(j['expiry'] as String),
  );
}
