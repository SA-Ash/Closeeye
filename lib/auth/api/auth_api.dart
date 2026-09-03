import 'package:http/http.dart' as http;

import 'dest.dart';
import 'session.dart';

/// Anything the sign-in screens need, and nothing else. The screens never
/// touch HTTP or a provider SDK directly, so the whole flow can be driven by
/// [FakeAuthApi] under test without a server or a native sheet.
abstract interface class AuthApi {
  Future<Session> google();
  Future<Session> apple();
  Future<void> sendCode(Dest to);
  Future<Session> checkCode(Dest to, String code);

  /// The session already on the device, refreshed if it had gone stale, or
  /// null if there is nothing to come back to.
  ///
  /// Throws instead of returning null when the answer is not knowable — an
  /// unreachable server is not the same as being signed out.
  Future<Session?> restore();
  Future<void> signOut();

  /// Every authenticated call the rest of the app makes goes through here.
  /// It attaches the access token and, on the one 401 that means the token
  /// expired in flight, renews once and sends the request again.
  ///
  /// On the interface rather than the HTTP class so feature code can be
  /// tested against [FakeAuthApi] without a server.
  Future<http.Response> send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  });
}

/// A failure with something worth showing a person. [cancelled] is the one
/// case the screens swallow: closing the Google or Apple sheet is an answer,
/// not an error.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code = ''});

  const AuthFailure.cancelled() : message = '', code = 'cancelled';

  const AuthFailure.offline(this.message) : code = 'offline';

  final String message;
  final String code;

  bool get quiet => code == 'cancelled';

  /// The server said no, as opposed to never having heard the question. Only
  /// these two mean the session is genuinely dead; everything else is worth
  /// trying again with the tokens still in hand.
  bool get rejected => code == 'unauthorized' || code == 'token_reuse';

  @override
  String toString() => message;
}
