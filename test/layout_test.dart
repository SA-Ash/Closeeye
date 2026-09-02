import 'package:closeeye_family/auth/identity.dart';
import 'package:closeeye_family/setup/profile.dart';
import 'package:closeeye_family/space/demo.dart';
import 'package:closeeye_family/space/shell.dart';
import 'package:closeeye_family/you/membership.dart';
import 'package:closeeye_family/you/prefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fonts.dart';

/// The worst case a real user can reach: the narrowest phone we care about,
/// with the text size turned all the way up on the You tab.
const Size _narrow = Size(320 * 3, 844 * 3);

Profile _profile() {
  final Profile p = Profile(
    identity: const Identity(
      route: AuthRoute.google,
      name: 'Sarah Menon',
      email: 'sarah.menon@gmail.com',
      phone: '2015550148',
      dial: '+1',
    ),
  );
  Demo.fill(p);
  p.prefs.textScale = Prefs.maxText;
  return p;
}

/// Drags a tab's list all the way down. A ListView only builds what it can
/// show, so anything below the fold is never laid out — and never checked —
/// until it has been scrolled past.
Future<void> _sweep(WidgetTester t) async {
  final Finder list = find.byType(Scrollable).first;
  for (int i = 0; i < 14; i++) {
    await t.drag(list, const Offset(0, -400));
    await t.pumpAndSettle();
  }
}

/// Back to the top, so the header is tappable again after a sweep.
Future<void> _top(WidgetTester t) async {
  final Finder list = find.byType(Scrollable).first;
  for (int i = 0; i < 14; i++) {
    await t.drag(list, const Offset(0, 400));
    await t.pumpAndSettle();
  }
}

/// Rows low on the You tab are below the fold at this size, and a ListView
/// only builds what it can show.
Future<void> _reach(WidgetTester t, Finder target) async {
  await t.scrollUntilVisible(
    target,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await t.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('every tab lays out on a narrow phone at the largest text '
      'size', (WidgetTester t) async {
    final Profile p = _profile();
    t.view.physicalSize = _narrow;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    await t.pumpWidget(MaterialApp(home: SpaceShell(profile: p)));
    await t.pumpAndSettle();

    await _sweep(t);
    for (final String tab in <String>['Family', 'Letters', 'You', 'Home']) {
      await t.tap(find.text(tab));
      await t.pumpAndSettle();
      await _sweep(t);
    }

    // The sweep has to have reached the bottom of Home, or it proves nothing.
    expect(find.text('Arrange it'), findsOneWidget);
  });

  testWidgets('the You tab reaches its screens from the shell', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    t.view.physicalSize = _narrow;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    await t.pumpWidget(MaterialApp(home: SpaceShell(profile: p)));
    await t.pumpAndSettle();

    await t.tap(find.text('You'));
    await t.pumpAndSettle();
    expect(find.text('YOUR ACCOUNT'), findsOneWidget);

    // The account row opens the edit screen.
    await t.tap(find.text('sarah.menon@gmail.com'));
    await t.pumpAndSettle();
    expect(find.text('Change photo'), findsOneWidget);
    await t.tap(find.text('Edit profile'));
    await t.pumpAndSettle();

    // The membership card opens the membership screen.
    await t.tap(find.text('Free until 12 October'));
    await t.pumpAndSettle();
    expect(find.text("WHAT'S INCLUDED"), findsOneWidget);
    await t.tap(find.text('Your membership'));
    await t.pumpAndSettle();

    // Support and the policies.
    await _reach(t, find.text('Support'));
    await t.tap(find.text('Support'));
    await t.pumpAndSettle();
    expect(find.text('REACH US'), findsOneWidget);
    await t.tap(find.text('Support').first);
    await t.pumpAndSettle();

    await _reach(t, find.text('Privacy policy'));
    await t.tap(find.text('Privacy policy'));
    await t.pumpAndSettle();
    expect(find.text('OUR PROMISES'), findsOneWidget);
    await t.tap(find.text('Privacy policy').first);
    await t.pumpAndSettle();

    await _reach(t, find.text('Terms of use'));
    await t.tap(find.text('Terms of use'));
    await t.pumpAndSettle();
    expect(find.text('Using Close Eye'), findsOneWidget);
    await _reach(t, find.text('Not for emergencies'));
    expect(find.text('Not for emergencies'), findsOneWidget);
  });

  testWidgets('a lapsed space renews and comes back', (WidgetTester t) async {
    final Profile p = _profile()..membership.standing = Standing.ended;
    t.view.physicalSize = _narrow;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    await t.pumpWidget(MaterialApp(home: SpaceShell(profile: p)));
    await t.pumpAndSettle();

    await t.tap(find.text('You'));
    await t.pumpAndSettle();
    await t.tap(find.text('Your space is paused'));
    await t.pumpAndSettle();

    await t.tap(find.text('Renew for ₹1,500 a month'));
    await t.pumpAndSettle();
    expect(find.text('CHOOSE A PLAN'), findsOneWidget);

    await _reach(t, find.text('Renew · ₹15,000'));
    await t.tap(find.text('Renew · ₹15,000'));
    await t.pumpAndSettle(const Duration(seconds: 5));
    expect(p.membership.standing, Standing.active);
    expect(find.text('Back to your space'), findsOneWidget);

    await t.tap(find.text('Back to your space'));
    await t.pumpAndSettle();
    expect(find.text('YOUR ACCOUNT'), findsOneWidget);
  });

  testWidgets('switching to a joined space changes what the tab shows', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    t.view.physicalSize = _narrow;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    await t.pumpWidget(MaterialApp(home: SpaceShell(profile: p)));
    await t.pumpAndSettle();

    await t.tap(find.text('Family'));
    await t.pumpAndSettle();
    expect(find.text('Your people'), findsOneWidget);

    await t.tap(find.text("Sarah's"));
    await t.pumpAndSettle();
    await t.tap(find.text("Ramesh's space"));
    await t.pumpAndSettle();

    expect(p.spaceAt, 1);
    expect(find.text("Ramesh's people"), findsOneWidget);
    expect(find.text('WHAT YOU CANNOT DO HERE'), findsOneWidget);
    await _sweep(t);
    await _top(t);

    // A person in a joined space opens as a guest.
    await t.tap(find.text('Lakshmi aunty'));
    await t.pumpAndSettle();
    expect(find.text('Write to her'), findsOneWidget);
    expect(find.text("Cared for in Ramesh's space"), findsOneWidget);
    await _sweep(t);
    await _top(t);

    await t.tap(find.text('Lakshmi aunty').first);
    await t.pumpAndSettle();

    // And back to your own.
    await t.tap(find.text("Ramesh's"));
    await t.pumpAndSettle();
    await t.tap(find.text("Sarah's space"));
    await t.pumpAndSettle();
    expect(p.spaceAt, 0);
    expect(find.text('Your people'), findsOneWidget);
  });
}
