import 'package:closeeye_family/app/app.dart';
import 'package:closeeye_family/onboarding/slides.dart';
import 'package:closeeye_family/onboarding/widgets/step_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fonts.dart';

void main() {
  setUpAll(loadAppFonts);

  const Size tall = Size(390, 844);
  const Size short = Size(375, 667);

  Future<void> boot(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CloseEyeApp());
    await tester.pumpAndSettle();
  }

  double progress(WidgetTester tester) =>
      tester.widget<StepBar>(find.byType(StepBar)).progress;

  testWidgets('fits tall and short screens', (WidgetTester tester) async {
    for (final Size size in <Size>[tall, short]) {
      await boot(tester, size);
      expect(tester.takeException(), isNull, reason: 'overflowed at $size');
      expect(find.text(slides.first.headline), findsOneWidget);
    }
  });

  testWidgets('advances a step per tap, label morphs last', (
    WidgetTester tester,
  ) async {
    await boot(tester, tall);
    expect(progress(tester), 0);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(progress(tester), closeTo(1, 0.001));
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(progress(tester), closeTo(2, 0.001));
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
  });

  testWidgets('bar tracks a partial drag', (WidgetTester tester) async {
    await boot(tester, tall);
    final TestGesture g = await tester.startGesture(const Offset(300, 400));
    await g.moveBy(Offset(-tall.width * 0.4, 0));
    await tester.pump();

    expect(progress(tester), greaterThan(0.3));
    expect(progress(tester), lessThan(0.5));

    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets('Get Started exits', (WidgetTester tester) async {
    await boot(tester, tall);
    for (int i = 0; i < slides.length - 1; i++) {
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(StepBar), findsNothing);
    expect(find.text('Close Eye'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('Skip exits', (WidgetTester tester) async {
    await boot(tester, tall);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(StepBar), findsNothing);
    expect(find.text('Stay close to the people you love.'), findsOneWidget);
    expect(find.text('Send me a code'), findsOneWidget);
  });

  testWidgets('sign-in fits every screen we care about', (
    WidgetTester tester,
  ) async {
    // The narrowest phone we support, as well as the two the onboarding
    // slides are checked against.
    for (final Size size in <Size>[tall, short, const Size(320, 640)]) {
      // A fresh tree each time — pumping the app again would keep the route
      // pushed by the previous size.
      await tester.pumpWidget(const SizedBox.shrink());
      await boot(tester, size);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Continue with Google'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'overflowed at $size');
    }
  });
}
