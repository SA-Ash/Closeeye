import 'dart:convert';

import 'package:closeeye_family/app/app.dart';
import 'package:closeeye_family/auth/api/auth_api.dart';
import 'package:closeeye_family/auth/api/auth_scope.dart';
import 'package:closeeye_family/auth/api/session.dart';
import 'package:closeeye_family/auth/api/vault.dart';
import 'package:closeeye_family/auth/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';

/// Drives the real app against the real server on a real platform. Nothing
/// here is faked: the HTTP goes out, Postgres writes rows, and the tokens
/// land on the simulator's Keychain — which is the one part no unit test can
/// reach.
///
/// Needs the server running with OTP_ECHO=true, so the code can be read from
/// the response rather than off a log the device cannot see.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final Uri base = Uri.parse(Backend.base);

  /// A different number per run, so a re-run is a fresh account and never
  /// trips the five-codes-per-quarter-hour limit on the previous one. Ten
  /// digits, because the field will not enable the button on anything else.
  String freshNumber() {
    final int n = DateTime.now().microsecondsSinceEpoch % 1000000000;
    return '9${n.toString().padLeft(9, '0')}';
  }

  setUp(() async {
    await SecureVault().clear();
  });

  testWidgets('signs in by number, and is still signed in after a restart', (
    WidgetTester t,
  ) async {
    final String number = freshNumber();

    await t.pumpWidget(const CloseEyeApp());
    await t.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget, reason: 'nothing stored yet');
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);

    await t.enterText(find.byType(TextField).first, number);
    await t.pumpAndSettle();
    await t.tap(find.text('Send me a code'));
    await t.pumpAndSettle(const Duration(seconds: 10));

    expect(
      find.text('STEP 2 OF 2'),
      findsOneWidget,
      reason: 'reaching this screen means the server accepted the number',
    );

    final String code = await _codeFor(base, number);
    await t.enterText(find.byType(EditableText).first, code);
    await t.pumpAndSettle();
    await t.tap(find.text('Verify and continue'));
    await t.pumpAndSettle(const Duration(seconds: 10));

    expect(find.text('Your details'), findsOneWidget);

    final Session? kept = await SecureVault().read();
    expect(kept, isNotNull, reason: 'the session reached the Keychain');
    expect(kept!.account.phone, '+91$number');

    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(const CloseEyeApp());
    await t.pumpAndSettle(const Duration(seconds: 10));

    expect(
      find.text('Skip'),
      findsNothing,
      reason: 'a stored session skips onboarding',
    );
    expect(
      find.text('Your details'),
      findsOneWidget,
      reason: 'no name yet, so back to the step they stopped on',
    );
  });

  testWidgets('a wrong code is refused by the server, not by the app', (
    WidgetTester t,
  ) async {
    final String number = freshNumber();

    await t.pumpWidget(const CloseEyeApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();

    await t.enterText(find.byType(TextField).first, number);
    await t.pumpAndSettle();
    await t.tap(find.text('Send me a code'));
    await t.pumpAndSettle(const Duration(seconds: 10));

    final String code = await _codeFor(base, number);
    final String wrong = code == '000000' ? '111111' : '000000';

    await t.enterText(find.byType(EditableText).first, wrong);
    await t.pumpAndSettle();
    await t.tap(find.text('Verify and continue'));
    await t.pumpAndSettle(const Duration(seconds: 10));

    expect(find.text("That code doesn't match"), findsOneWidget);
    expect(find.text('Your details'), findsNothing);
    expect(await SecureVault().read(), isNull, reason: 'nothing was stored');
  });

  testWidgets('signing out clears the Keychain', (WidgetTester t) async {
    final String number = freshNumber();

    await t.pumpWidget(const CloseEyeApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, number);
    await t.pumpAndSettle();
    await t.tap(find.text('Send me a code'));
    await t.pumpAndSettle(const Duration(seconds: 10));

    final String code = await _codeFor(base, number);
    await t.enterText(find.byType(EditableText).first, code);
    await t.pumpAndSettle();
    await t.tap(find.text('Verify and continue'));
    await t.pumpAndSettle(const Duration(seconds: 10));

    expect(await SecureVault().read(), isNotNull);

    final AuthApi api = AuthScope.of(t.element(find.byType(Scaffold).first));
    await api.signOut();
    await t.pumpAndSettle();

    expect(await SecureVault().read(), isNull);
  });

  testWidgets('an authenticated request reaches a guarded route', (
    WidgetTester t,
  ) async {
    final String number = freshNumber();

    await t.pumpWidget(const CloseEyeApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, number);
    await t.pumpAndSettle();
    await t.tap(find.text('Send me a code'));
    await t.pumpAndSettle(const Duration(seconds: 10));

    final String code = await _codeFor(base, number);
    await t.enterText(find.byType(EditableText).first, code);
    await t.pumpAndSettle();
    await t.tap(find.text('Verify and continue'));
    await t.pumpAndSettle(const Duration(seconds: 10));

    final AuthApi api = AuthScope.of(t.element(find.byType(Scaffold).first));
    final http.Response res = await api.send('GET', '/me');

    expect(res.statusCode, 200);
    final Map<String, dynamic> body =
        jsonDecode(res.body) as Map<String, dynamic>;
    expect(body['user']['phone'], '+91$number');
  });
}

/// Asks the server for a code and reads it straight back out of the reply.
/// Only possible because the server was started with OTP_ECHO=true; without
/// it the response carries nothing but `sent`.
Future<String> _codeFor(Uri base, String number) async {
  final http.Response res = await http.post(
    base.resolve('/auth/otp/start'),
    headers: const <String, String>{'content-type': 'application/json'},
    body: jsonEncode(<String, dynamic>{
      'channel': 'sms',
      'dial': '+91',
      'phone': number,
    }),
  );
  final Map<String, dynamic> json =
      jsonDecode(res.body) as Map<String, dynamic>;
  final String? code = json['code'] as String?;
  if (code == null) {
    throw StateError(
      'The server did not return a code. Start it with OTP_ECHO=true.',
    );
  }
  return code;
}
