abstract final class Auth {
  static const int phoneLen = 10;
  static const int codeLen = 6;
  static const String region = 'IN';
  static const String dialCode = '+91';
  static const String sample = '98765 43210';
  static const Duration resend = Duration(seconds: 30);
  static const String voiceLine = '+918001234567';
  static const String stubName = 'Sarah Menon';
  static const String devCode = '482913';
}

/// Where the app looks for its own server, and which OAuth clients it
/// presents. All four are set with `--dart-define` so a build can be pointed
/// at a different environment without editing source.
///
/// `10.0.2.2` rather than `localhost` on the Android emulator: localhost
/// there is the emulated device itself, not the machine running the server.
abstract final class Backend {
  static const String base = String.fromEnvironment(
    'CLOSEEYE_API',
    defaultValue: 'http://localhost:8080',
  );

  /// The iOS OAuth client. Unused on Android, which reads its client from
  /// the package name and signing certificate instead.
  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
  );

  /// The *web* client id, and the one the server checks. Google stamps this
  /// into the token's `aud` whenever it is set, on both platforms — which is
  /// why GOOGLE_CLIENT_IDS on the server must contain this value and not the
  /// per-platform one.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
}
