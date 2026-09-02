import 'package:closeeye_family/auth/identity.dart';
import 'package:closeeye_family/family/care.dart';
import 'package:closeeye_family/family/care_screen.dart';
import 'package:closeeye_family/family/family_screen.dart';
import 'package:closeeye_family/family/pay_screen.dart';
import 'package:closeeye_family/family/person_screen.dart';
import 'package:closeeye_family/family/starting_screen.dart';
import 'package:closeeye_family/setup/profile.dart';
import 'package:closeeye_family/space/billing.dart';
import 'package:closeeye_family/space/demo.dart';
import 'package:closeeye_family/space/member.dart';
import 'package:closeeye_family/theme/palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fonts.dart';

Profile _profile() {
  final Profile p = Profile(
    identity: const Identity(
      route: AuthRoute.email,
      name: 'Sarah',
      email: 'sarah.menon@gmail.com',
    ),
  );
  Demo.fill(p);
  return p;
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(backgroundColor: Palette.canvas, body: child),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('family list splits care from circle', (WidgetTester t) async {
    final Profile p = _profile();
    await _pump(
      t,
      FamilyScreen(
        space: p.own,
        pad: 0,
        onAdd: () {},
        onOpen: (_) {},
        onListen: (_) {},
        onReply: (_) {},
        onSwitch: () {},
      ),
    );

    expect(find.text('LOOKING AFTER'), findsOneWidget);
    expect(find.text('IN THE CIRCLE WITH YOU'), findsOneWidget);
    expect(find.text('3 CARE PLANS'), findsOneWidget);
    expect(find.text('Nanna'), findsOneWidget);
    expect(find.text('Vijay uncle'), findsOneWidget);
  });

  testWidgets('every care state renders on a person', (WidgetTester t) async {
    final Profile p = _profile();
    for (int i = 0; i < p.members.length; i++) {
      final Member m = p.members[i];
      await _pump(
        t,
        PersonScreen(
          member: m,
          index: i,
          pad: 0,
          onBack: () {},
          onListen: () {},
          onReply: () {},
          onAsk: () {},
          onInvite: () {},
          onDrop: () {},
          onBoard: (_) {},
          onManage: () {},
          onPay: (_) {},
          memories: 2,
          reports: 1,
        ),
      );
      expect(find.text(m.name), findsWidgets, reason: m.name);
    }

    expect(
      p.members.where((Member m) => m.care.mine).length,
      3,
      reason: 'three paid plans in the demo space',
    );
  });

  testWidgets('manage, pay and starting all draw', (WidgetTester t) async {
    final Profile p = _profile();
    final Member amma = p.members.firstWhere((Member m) => m.name == 'Amma');

    await _pump(
      t,
      CareScreen(
        member: amma,
        index: 0,
        pad: 0,
        onBack: () {},
        onPay: (_) {},
        onPause: () {},
        onCancel: () {},
      ),
    );
    expect(find.text('Her care is running'), findsOneWidget);
    expect(find.text('ACTIVE · RENEWS 4 OCTOBER'), findsOneWidget);
    expect(find.text('Meena · since May'), findsOneWidget);

    for (final PayMode mode in PayMode.values) {
      await _pump(
        t,
        PayScreen(
          member: amma,
          mode: mode,
          pad: 0,
          onBack: () {},
          onPaid: (Term term, bool auto) {},
        ),
      );
      expect(find.text('BEST VALUE'), findsOneWidget, reason: '$mode');
      expect(find.text('₹12,000'), findsOneWidget, reason: '$mode');
    }

    await _pump(
      t,
      StartingScreen(
        member: amma,
        mode: PayMode.resume,
        paid: 12000,
        pad: 0,
        email: 'sarah.menon@gmail.com',
        onDone: () {},
      ),
    );
    expect(find.text("Starting Amma's care again"), findsOneWidget);
    expect(find.text('Payment received'), findsOneWidget);
    expect(find.text('₹12,000 · UPI · Google Pay'), findsOneWidget);

    // Let the three beats run through to the finished state.
    await t.pump(const Duration(seconds: 4));
    expect(find.text('Back to Amma'), findsOneWidget);
  });

  testWidgets('each person state offers its own actions', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    // Tall enough that the whole list is built, not just what fits.
    t.view.physicalSize = const Size(390 * 3, 1600 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    Widget person(Member m, {bool elder = false}) => PersonScreen(
      member: m,
      index: p.members.indexOf(m),
      pad: 0,
      elder: elder,
      onBack: () {},
      onListen: () {},
      onReply: () {},
      onAsk: () {},
      onInvite: () {},
      onDrop: () {},
      onBoard: (_) {},
      onManage: () {},
      onPay: (_) {},
      onGuardian: () {},
      memories: 0,
      reports: 0,
    );

    // Joined, nothing shared yet.
    final Member nanna = p.members.firstWhere((Member m) => m.name == 'Nanna')
      ..headline = null
      ..letter = Duration.zero;
    await _pump(t, person(nanna));
    expect(find.text('Write or record back'), findsOneWidget);
    expect(find.text('Break the silence first'), findsOneWidget);
    expect(find.text('Ask about Nanna'), findsOneWidget);
    expect(find.text('Nothing shared yet to go on'), findsOneWidget);
    expect(find.text('Request a Guardian visit'), findsOneWidget);
    expect(find.text('Someone nearby looks in on him'), findsOneWidget);
    expect(find.text('Memories'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);

    // Invited, not joined.
    final Member ravi = p.members.firstWhere((Member m) => m.name == 'Ravi');
    await _pump(t, person(ravi));
    expect(find.text('Read the code out to them'), findsOneWidget);
    expect(find.text('Often easier than a message'), findsOneWidget);
    expect(find.text('Available once they join'), findsOneWidget);
    expect(find.text('Withdraw the invite'), findsOneWidget);
    expect(find.text('Removes them from your space'), findsOneWidget);
    expect(find.text('Request a Guardian visit'), findsNothing);

    // Read.
    final Member priya = p.members.firstWhere((Member m) => m.name == 'Priya');
    await _pump(t, person(priya));
    expect(find.text('See it again'), findsOneWidget);
    expect(find.text("You haven't replied yet"), findsOneWidget);
    expect(find.text('Ask about Priya'), findsOneWidget);
    expect(find.text('Her week, in her own words'), findsOneWidget);

    // The elder sees the same rows without anything to arrange or pay for.
    await _pump(t, person(nanna, elder: true));
    expect(find.text('Write or record back'), findsOneWidget);
    expect(find.text('Memories'), findsOneWidget);
    expect(find.text('Request a Guardian visit'), findsNothing);
    expect(find.text('HIS CARE'), findsNothing);
    expect(find.text('Manage his care'), findsNothing);
  });
}
