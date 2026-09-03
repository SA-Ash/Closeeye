import 'package:closeeye_family/app/app.dart';
import 'package:closeeye_family/auth/api/auth_api.dart';
import 'package:closeeye_family/auth/api/fake_auth_api.dart';
import 'package:closeeye_family/auth/dial_codes.dart';
import 'package:closeeye_family/setup/widgets/locked_phone.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fonts.dart';

Future<void> _open(WidgetTester t, FakeAuthApi api) async {
  await t.pumpWidget(const SizedBox.shrink());
  t.view
    ..physicalSize = const Size(390 * 3, 844 * 3)
    ..devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(CloseEyeApp(api: api));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  group('splitting a stored number back apart', () {
    test('takes the longest matching code, not the first', () {
      expect(DialCodes.split('+919876543210'), (DialCodes.byDial('+91'), '9876543210'));
      expect(DialCodes.split('+6591234567'), (DialCodes.byDial('+65'), '91234567'));
      expect(DialCodes.split('+12025550143'), (DialCodes.byDial('+1'), '2025550143'));
      expect(DialCodes.split('+8801712345678'), (DialCodes.byDial('+880'), '1712345678'));
    });

    test('leaves a number it does not recognise whole and editable', () {
      final (DialCode code, String rest) = DialCodes.split('+99900011122');
      expect(code, DialCodes.initial);
      expect(rest, '99900011122');
    });
  });

  testWidgets('with nothing stored it opens on onboarding as it always did', (
    WidgetTester t,
  ) async {
    await _open(t, FakeAuthApi());
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('a stored session goes straight in, past onboarding', (
    WidgetTester t,
  ) async {
    await _open(
      t,
      FakeAuthApi.signedIn(named: 'Sarah Menon', number: '+919876543210'),
    );

    expect(find.text('Skip'), findsNothing, reason: 'onboarding is behind them');
    expect(find.text('Continue with Google'), findsNothing);
  });

  testWidgets('someone who never gave a name lands back on that step', (
    WidgetTester t,
  ) async {
    await _open(t, FakeAuthApi.signedIn(number: '+919876543210'));

    expect(find.text('Your details'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('a number already on the account comes back proved', (
    WidgetTester t,
  ) async {
    await _open(t, FakeAuthApi.signedIn(number: '+919876543210'));

    expect(
      find.byType(LockedPhone),
      findsOneWidget,
      reason: 'the server only stores a number a route already verified',
    );
    expect(find.text('Continue'), findsOneWidget);
    expect(
      find.text('Send me a code'),
      findsNothing,
      reason: 'there is nothing left to prove',
    );
  });

  testWidgets('an unreachable server offers to try again, not to sign in', (
    WidgetTester t,
  ) async {
    final FakeAuthApi api = FakeAuthApi.signedIn(named: 'Sarah Menon')
      ..balks = const AuthFailure.offline("Can't reach Close Eye.");

    await _open(t, api);

    expect(find.text("Can't reach Close Eye."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(
      find.text('Continue with Google'),
      findsNothing,
      reason: 'they are signed in; the server just could not be asked',
    );

    api.balks = null;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();

    expect(find.text('Try again'), findsNothing);
  });
}
