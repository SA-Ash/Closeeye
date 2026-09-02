import 'package:closeeye_family/app/app.dart';
import 'package:closeeye_family/auth/config.dart';
import 'package:closeeye_family/setup/widgets/progress_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fonts.dart';

Future<void> _toSignIn(WidgetTester t) async {
  // A fresh tree each time — pumping the app again would keep the routes
  // pushed by the previous run.
  await t.pumpWidget(const SizedBox.shrink());
  t.view
    ..physicalSize = const Size(390 * 3, 844 * 3)
    ..devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(const CloseEyeApp());
  await t.pumpAndSettle();
  await t.tap(find.text('Skip'));
  await t.pumpAndSettle();
}

/// The percentage the bar is animating towards.
int _bar(WidgetTester t) =>
    (t.widget<ProgressHeader>(find.byType(ProgressHeader)).to * 100).round();

void main() {
  setUpAll(loadAppFonts);

  group('the step count follows the route in', () {
    test('signing in by phone has already proved the number', () {
      final List<SetupStep> flow = Steps.flow(verify: false);
      expect(flow.contains(SetupStep.verify), isFalse);
      expect(flow.length, 5);
      expect(
        flow.map((SetupStep s) => (Steps.at(s, verify: false) * 100).round()),
        <int>[40, 55, 70, 85, 100],
      );
    });

    test('every other route has to confirm it', () {
      final List<SetupStep> flow = Steps.flow(verify: true);
      expect(flow.contains(SetupStep.verify), isTrue);
      expect(flow.length, 6);
      expect(
        flow.map((SetupStep s) => (Steps.at(s, verify: true) * 100).round()),
        <int>[40, 52, 64, 76, 88, 100],
      );
    });

    test('details starts at the floor whichever way you came in', () {
      for (final bool verify in <bool>[true, false]) {
        expect(Steps.at(SetupStep.details, verify: verify), Steps.floor);
        expect(Steps.at(SetupStep.sent, verify: verify), 1);
      }
    });

    test('it only ever climbs', () {
      for (final bool verify in <bool>[true, false]) {
        final List<SetupStep> flow = Steps.flow(verify: verify);
        for (int i = 1; i < flow.length; i++) {
          expect(
            Steps.at(flow[i], verify: verify),
            greaterThan(Steps.at(flow[i - 1], verify: verify)),
            reason: '${flow[i]} after ${flow[i - 1]}',
          );
        }
      }
    });

    test('the bar animates from the number last seen', () {
      expect(Steps.before(SetupStep.details, verify: true), Steps.start);
      expect(
        Steps.before(SetupStep.place, verify: true),
        Steps.at(SetupStep.verify, verify: true),
      );
      expect(
        Steps.before(SetupStep.place, verify: false),
        Steps.at(SetupStep.details, verify: false),
      );
    });
  });

  testWidgets('signing in with Google asks for a code after the details', (
    WidgetTester t,
  ) async {
    await _toSignIn(t);
    await t.tap(find.text('Continue with Google'));
    await t.pumpAndSettle();

    expect(find.text('Your details'), findsOneWidget);
    expect(_bar(t), 40, reason: 'setup starts here, however you got in');

    // The button says what it will do, and waits for both fields. Google
    // supplies the name, so the number is what is still missing.
    expect(find.text('Send me a code'), findsOneWidget);
    expect(find.text('Add your number to continue'), findsOneWidget);

    // Clearing the name holds the button back again.
    await t.enterText(find.byType(TextField).first, '');
    await t.pumpAndSettle();
    expect(find.text('Enter your name to continue'), findsOneWidget);

    await t.enterText(find.byType(TextField).first, 'Sarah Menon');
    await t.pumpAndSettle();

    await t.enterText(
      find.byType(TextField).last,
      Auth.sample.replaceAll(' ', ''),
    );
    await t.pumpAndSettle();
    expect(find.text('We will text you a six-digit code'), findsOneWidget);

    await t.tap(find.text('Send me a code'));
    await t.pumpAndSettle();

    // The code screen is part of setup now, and numbered as such.
    expect(find.text('STEP 2 OF 6'), findsOneWidget);
    expect(_bar(t), 52);

    await t.enterText(find.byType(EditableText).first, Auth.devCode);
    await t.pumpAndSettle();
    await t.tap(find.text('Verify and continue'));
    await t.pumpAndSettle();

    expect(find.text('Where you live'), findsOneWidget);
    expect(_bar(t), 64, reason: 'third of six');
  });

  testWidgets('signing in by phone still counts five steps', (
    WidgetTester t,
  ) async {
    await _toSignIn(t);

    await t.enterText(
      find.byType(TextField).first,
      Auth.sample.replaceAll(' ', ''),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Send me a code'));
    await t.pumpAndSettle();

    // Sign-in's own code screen keeps its own numbering and no bar.
    expect(find.text('STEP 2 OF 2'), findsOneWidget);
    expect(find.byType(ProgressHeader), findsNothing);

    await t.enterText(find.byType(EditableText).first, Auth.devCode);
    await t.pumpAndSettle();
    await t.tap(find.text('Verify and continue'));
    await t.pumpAndSettle();

    expect(find.text('Your details'), findsOneWidget);
    expect(_bar(t), 40, reason: 'the same floor as every other route');

    // The number is already proved, so there is nothing to send.
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Send me a code'), findsNothing);

    await t.enterText(find.byType(TextField).first, 'Sarah Menon');
    await t.pumpAndSettle();
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();

    expect(find.text('Where you live'), findsOneWidget);
    expect(_bar(t), 55, reason: 'second of five');
  });
}
