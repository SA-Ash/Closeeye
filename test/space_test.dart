import 'package:closeeye_family/auth/identity.dart';
import 'package:closeeye_family/family/care.dart';
import 'package:closeeye_family/family/care_screen.dart';
import 'package:closeeye_family/family/family_screen.dart';
import 'package:closeeye_family/family/person_screen.dart';
import 'package:closeeye_family/family/space.dart';
import 'package:closeeye_family/family/space_sheet.dart';
import 'package:closeeye_family/setup/profile.dart';
import 'package:closeeye_family/space/demo.dart';
import 'package:closeeye_family/space/member.dart';
import 'package:closeeye_family/theme/palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Profile _profile() {
  final Profile p = Profile(
    identity: const Identity(
      route: AuthRoute.google,
      name: 'Sarah Menon',
      email: 'sarah.menon@gmail.com',
    ),
  );
  Demo.fill(p);
  return p;
}

Future<void> _pump(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(390 * 3, 1600 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: Scaffold(backgroundColor: Palette.canvas, body: child),
    ),
  );
  await t.pump();
}

Widget _list(Space s, {ValueChanged<int>? onOpen}) => FamilyScreen(
  space: s,
  pad: 0,
  onAdd: () {},
  onOpen: onOpen ?? (_) {},
  onListen: (_) {},
  onReply: (_) {},
  onSwitch: () {},
);

void main() {
  testWidgets('your own space splits care from circle and sums it up', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    await _pump(t, _list(p.own));

    expect(find.text('YOUR SPACE'), findsOneWidget);
    expect(find.text('Your people'), findsOneWidget);
    expect(find.text("Sarah's"), findsOneWidget);
    expect(find.text('LOOKING AFTER'), findsOneWidget);
    expect(find.text('3 CARE PLANS'), findsOneWidget);
    expect(find.text('IN THE CIRCLE WITH YOU'), findsOneWidget);

    // The summary card says what each plan is doing without opening anyone.
    expect(
      find.textContaining('care active, next visit Thursday'),
      findsOneWidget,
    );
    expect(
      find.textContaining('care paused by you, resume anytime'),
      findsOneWidget,
    );
    expect(
      find.textContaining('payment failed, visits stop in 3 days'),
      findsOneWidget,
    );
  });

  testWidgets('a joined space shows presence and says what you cannot do', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    final Space ramesh = p.spaces[1];
    int? opened;
    await _pump(t, _list(ramesh, onOpen: (int i) => opened = i));

    expect(find.text('JOINED SPACE'), findsOneWidget);
    expect(find.text("Ramesh's people"), findsOneWidget);
    expect(find.textContaining("You're here as a neighbour"), findsOneWidget);
    expect(find.text('PEOPLE HERE'), findsOneWidget);
    expect(find.text('Present today'), findsOneWidget);
    expect(find.text('London · owner'), findsOneWidget);

    // No care anywhere in someone else's space.
    expect(find.text('LOOKING AFTER'), findsNothing);
    expect(find.text('WHAT YOU CANNOT DO HERE'), findsOneWidget);
    expect(find.text('See their check-ins or visit notes'), findsOneWidget);
    expect(find.text('Arrange care or add someone new'), findsOneWidget);
    expect(find.text('Add someone dear'), findsNothing);

    await t.tap(find.text('Lakshmi aunty'));
    await t.pump();
    expect(opened, 0);
  });

  testWidgets('a guest sees where care lives, not the care itself', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    final Space ramesh = p.spaces[1];
    final Member lakshmi = ramesh.people.first;
    bool called = false;

    await _pump(
      t,
      PersonScreen(
        member: lakshmi,
        index: 0,
        pad: 0,
        guest: true,
        role: ramesh.role,
        onBack: () {},
        onListen: () {},
        onReply: () {},
        onAsk: () {},
        onInvite: () {},
        onDrop: () {},
        onBoard: (_) {},
        onManage: () {},
        onPay: (_) {},
        onCall: () => called = true,
        onMore: () {},
        memories: 0,
        reports: 0,
      ),
    );

    expect(find.text("Amma's neighbour · Chennai"), findsOneWidget);
    expect(find.text('Write to her'), findsOneWidget);
    expect(find.text('LOOKED AFTER ELSEWHERE'), findsOneWidget);
    expect(find.text('Her own family arranges her care'), findsOneWidget);
    expect(find.text("Cared for in Ramesh's space"), findsOneWidget);
    expect(find.text('Neighbour'), findsOneWidget);

    // None of the owner's affordances are here.
    expect(find.text('Memories'), findsNothing);
    expect(find.text('Manage her care'), findsNothing);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);

    await t.tap(find.text('Call'));
    await t.pump();
    expect(called, isTrue);
  });

  testWidgets('the switcher lists your space, the joined ones, and the rule', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    SpacePick? picked;

    await _pump(
      t,
      Builder(
        builder: (BuildContext c) => Center(
          child: TextButton(
            onPressed: () async {
              picked = await openSpaceSheet(c, p);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await t.tap(find.text('open'));
    await t.pumpAndSettle();

    expect(find.text('YOU LOOK AFTER'), findsOneWidget);
    expect(find.text("Sarah's space"), findsOneWidget);
    expect(find.text('7 people · you pay'), findsOneWidget);
    expect(find.text("YOU'VE JOINED · 2 OF 5"), findsOneWidget);
    expect(find.text("Ramesh's space"), findsOneWidget);
    expect(find.text('Your cousin in Pune'), findsOneWidget);
    expect(find.text('Join with a code'), findsOneWidget);
    expect(
      find.text('You can be looked after in one space only.'),
      findsOneWidget,
    );

    await t.tap(find.text("Ramesh's space"));
    await t.pumpAndSettle();
    expect(picked?.index, 1);
    expect(picked?.join, isFalse);
  });

  testWidgets('a paused plan reads as resting, with its facts', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    final Member gita = p.members.firstWhere((Member m) => m.name == 'Gita');

    await _pump(
      t,
      CareScreen(
        member: gita,
        index: 2,
        pad: 0,
        onBack: () {},
        onPay: (PayMode _) {},
        onPause: () {},
        onCancel: () {},
      ),
    );

    expect(find.text('PAUSED SINCE 2 SEPTEMBER'), findsOneWidget);
    expect(find.text('Her care is resting, not ended'), findsOneWidget);
    expect(find.text('Resume her care · ₹2,400 a month'), findsOneWidget);
    expect(
      find.text('Visits restart within two days of resuming'),
      findsOneWidget,
    );
    expect(find.text('HER CARE PLAN'), findsOneWidget);
    expect(find.text('Two a month'), findsOneWidget);
    expect(find.text('Meena · since June'), findsOneWidget);
    expect(find.text('21 August'), findsOneWidget);
  });
}
