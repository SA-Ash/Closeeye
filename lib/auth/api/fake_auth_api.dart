import 'package:http/http.dart' as http;

import '../config.dart';
import '../identity.dart';
import 'auth_api.dart';
import 'dest.dart';
import 'session.dart';

/// Stands in for the server so the flow can be driven without one — in
/// widget tests, and on a laptop with nothing running. It answers to
/// [Auth.devCode] and nothing else, which is the same code the screens were
/// built against before there was a backend.
class FakeAuthApi implements AuthApi {
  FakeAuthApi({this.name = Auth.stubName, Session? signedIn, this.balks})
    : held = signedIn;

  /// A session already on the device, as though the app were reopened.
  factory FakeAuthApi.signedIn({String? named, String? number}) =>
      FakeAuthApi(
        signedIn: Session(
          account: Account(id: 'fake-held', name: named, phone: number),
          access: 'fake-access',
          refresh: 'fake-refresh',
          expiry: DateTime.now().add(const Duration(minutes: 15)),
        ),
      );

  final String name;

  /// What [restore] should throw instead of answering. Left mutable so a
  /// test can clear it and check that trying again recovers.
  AuthFailure? balks;

  final List<Dest> sent = <Dest>[];
  Session? held;

  int _n = 0;

  Session _make({String? named, String? mail, String? number}) {
    final Session s = Session(
      account: Account(
        id: 'fake-${++_n}',
        name: named,
        email: mail,
        phone: number,
      ),
      access: 'fake-access-$_n',
      refresh: 'fake-refresh-$_n',
      expiry: DateTime.now().add(const Duration(minutes: 15)),
    );
    held = s;
    return s;
  }

  @override
  Future<Session> google() async => _make(named: name);

  @override
  Future<Session> apple() async => _make(named: name);

  @override
  Future<void> sendCode(Dest to) async => sent.add(to);

  @override
  Future<Session> checkCode(Dest to, String code) async {
    if (code != Auth.devCode) {
      throw const AuthFailure("That code doesn't match", code: 'bad_code');
    }
    return to.mail
        ? _make(mail: to.value, named: Identity.nameFromEmail(to.value))
        : _make(number: '${to.dial}${to.value}');
  }

  @override
  Future<Session?> restore() async {
    final AuthFailure? no = balks;
    if (no != null) throw no;
    return held;
  }

  @override
  Future<void> signOut() async => held = null;

  /// What [send] should answer with. Set it in a test to stand in for a
  /// route that does not exist yet; left alone it fails loudly rather than
  /// quietly returning an empty body that reads as a real reply.
  Future<http.Response> Function(String method, String path, Map<String, dynamic>? body)?
  answers;

  @override
  Future<http.Response> send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    if (held == null) throw const AuthFailure('Sign in again to continue.');
    final Future<http.Response> Function(String, String, Map<String, dynamic>?)? reply =
        answers;
    if (reply == null) {
      throw UnimplementedError(
        'FakeAuthApi has no answer for $method $path. Set `answers` in the test.',
      );
    }
    return reply(method, path, body);
  }
}
