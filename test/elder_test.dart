import 'package:closeeye_family/auth/identity.dart';
import 'package:closeeye_family/elder/home_screen.dart';
import 'package:closeeye_family/elder/invitation.dart';
import 'package:closeeye_family/elder/invite_screen.dart';
import 'package:closeeye_family/family/family_screen.dart';
import 'package:closeeye_family/letters/choose_sheet.dart';
import 'package:closeeye_family/letters/letters_screen.dart';
import 'package:closeeye_family/setup/profile.dart';
import 'package:closeeye_family/space/demo.dart';
import 'package:closeeye_family/space/member.dart';
import 'package:closeeye_family/space/widgets/demo_tap.dart';
import 'package:closeeye_family/theme/palette.dart';
import 'package:closeeye_family/you/membership_screen.dart';
import 'package:closeeye_family/you/you_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fonts.dart';

Profile _elder() {
  final Profile p = Profile(
    identity: const Identity(route: AuthRoute.phone, name: 'Amma'),
  );
  Demo.elder(p);
  return p;
}

Future<void> _pump(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(390 * 3, 1400 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: Scaffold(backgroundColor: Palette.canvas, body: child),
    ),
  );
  await t.pump();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('home asks one question and shows what is waiting', (
    WidgetTester t,
  ) async {
    final Profile p = _elder();
    String? said;
    bool opened = false;

    Widget home() => ElderHome(
      profile: p,
      pad: 0,
      onCheckIn: (String how) => said = how,
      onSpeak: () {},
      onOpenInvite: () => opened = true,
      onListen: (_) {},
      onWrite: (_) {},
      onSeedUser: () {},
      onSeedElder: () {},
    );

    await _pump(t, home());

    // The same shape as the family home: greeting, who is about, the people
    // row — then the elder's own additions.
    expect(find.textContaining('are about today'), findsOneWidget);
    expect(find.text('SAY SOMETHING'), findsOneWidget);
    expect(find.text('Send Nanna a letter'), findsOneWidget);

    expect(find.text('How are you today?'), findsOneWidget);
    expect(find.text("I'm well"), findsOneWidget);
    expect(find.text('Not so good'), findsOneWidget);
    expect(find.text('Or tell them yourself'), findsOneWidget);
    expect(find.text('WAITING FOR YOU'), findsOneWidget);
    expect(find.text('Sent you a letter · 1:20'), findsOneWidget);

    // The invitation offers to explain itself, never to decide.
    expect(find.text('Ramesh has invited you'), findsOneWidget);
    await t.tap(find.text('Open'));
    await t.pump();
    expect(opened, isTrue);

    await t.tap(find.text("I'm well"));
    await t.pump();
    expect(said, 'well');

    // Once answered, the card settles rather than asking again.
    p.checkedIn = 'well';
    await _pump(t, home());
    expect(find.text("You said you're well today."), findsOneWidget);
    expect(find.text('How are you today?'), findsNothing);
  });

  testWidgets('an invitation says what changes, and either answer is fine', (
    WidgetTester t,
  ) async {
    final Profile p = _elder();
    bool yes = false;
    bool no = false;

    await _pump(
      t,
      InviteScreen(
        invite: p.invite!,
        pad: 0,
        onAccept: () => yes = true,
        onDecline: () => no = true,
      ),
    );

    expect(find.text('AN INVITATION'), findsOneWidget);
    expect(find.text("Lakshmi aunty's son · Chennai"), findsOneWidget);
    expect(
      find.textContaining("would like you in his family's space"),
      findsOneWidget,
    );
    expect(find.text('IF YOU SAY YES'), findsOneWidget);
    expect(
      find.text('Saying no is fine. Ramesh is only told you declined.'),
      findsOneWidget,
    );

    await t.tap(find.text('Yes, accept'));
    await t.pump();
    expect(yes, isTrue);

    await t.tap(find.text('No, thank you'));
    await t.pump();
    expect(no, isTrue);
  });

  testWidgets('the elder family list divides by closeness, not by care', (
    WidgetTester t,
  ) async {
    final Profile p = _elder()..invite!.state = Asked.declined;
    bool cleared = false;

    await _pump(
      t,
      FamilyScreen(
        space: p.own,
        pad: 0,
        elder: true,
        invite: p.invite,
        onClearNote: () => cleared = true,
        onAdd: () {},
        onOpen: (_) {},
        onListen: (_) {},
        onReply: (_) {},
        onSwitch: () {},
      ),
    );

    expect(find.text('YOUR FAMILY'), findsOneWidget);
    expect(find.text('Your people'), findsOneWidget);
    expect(
      find.text(
        "You declined Ramesh's invitation. Nothing more will be asked.",
      ),
      findsOneWidget,
    );

    // Partner, children and grandchildren together; the neighbour apart.
    expect(find.text('CLOSEST TO YOU'), findsOneWidget);
    expect(find.text('ALSO IN YOUR SPACE'), findsOneWidget);
    expect(find.text('Husband · here with you'), findsOneWidget);
    expect(find.text('Grandson · Bengaluru'), findsOneWidget);
    expect(find.text('Neighbour · Chennai'), findsOneWidget);

    // Nothing to arrange, nothing to pay, no space switcher.
    expect(find.text('LOOKING AFTER'), findsNothing);
    expect(find.text('3 CARE PLANS'), findsNothing);
    expect(find.text('Add someone dear'), findsNothing);
    expect(find.text("Amma's"), findsNothing);

    await t.tap(find.byIcon(Icons.close_rounded));
    await t.pump();
    expect(cleared, isTrue);
  });

  testWidgets('letters offers to record one', (WidgetTester t) async {
    final Profile p = _elder();
    bool recording = false;

    await _pump(
      t,
      LettersScreen(
        threads: p.threads,
        people: p.members,
        pad: 0,
        onOpen: (_) {},
        onStart: () {},
        onRecord: () => recording = true,
      ),
    );

    expect(find.text('Your letters'), findsOneWidget);
    expect(find.text('Voice letter · 1:20'), findsOneWidget);
    expect(find.text('Priya: Landed safely'), findsOneWidget);
    expect(find.text('You: Take care kanna'), findsOneWidget);

    await t.tap(find.text('Record a letter'));
    await t.pump();
    expect(recording, isTrue);
  });

  testWidgets('choosing who a letter is for', (WidgetTester t) async {
    final Profile p = Profile(
      identity: const Identity(route: AuthRoute.phone, name: 'Sarah'),
    );
    Demo.fill(p);
    Chosen? picked;

    await _pump(
      t,
      Builder(
        builder: (BuildContext c) => Center(
          child: TextButton(
            onPressed: () async {
              picked = await openChooseSheet(c, people: p.members);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await t.tap(find.text('open'));
    await t.pumpAndSettle();

    expect(find.text('WHO IS IT FOR'), findsOneWidget);
    expect(find.text('Choose someone'), findsOneWidget);
    expect(find.text('Whole Family'), findsOneWidget);
    expect(find.text('Everyone who has joined'), findsOneWidget);

    // Someone still to accept is offered, but marked as such.
    final Member ravi = p.members.firstWhere((Member m) => m.name == 'Ravi');
    expect(find.text('${ravi.kin.label} · invite pending'), findsOneWidget);

    await t.tap(find.text('Amma'));
    await t.pumpAndSettle();
    expect(picked?.member?.name, 'Amma');
    expect(picked?.everyone, isFalse);
  });

  testWidgets('Whole Family is its own answer', (WidgetTester t) async {
    final Profile p = Profile(
      identity: const Identity(route: AuthRoute.phone, name: 'Sarah'),
    );
    Demo.fill(p);
    Chosen? picked;

    await _pump(
      t,
      Builder(
        builder: (BuildContext c) => Center(
          child: TextButton(
            onPressed: () async {
              picked = await openChooseSheet(c, people: p.members);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('Whole Family'));
    await t.pumpAndSettle();

    expect(picked?.everyone, isTrue);
    expect(picked?.member, isNull);
    expect(picked?.name, 'Whole Family');
  });

  testWidgets('an elder sees their own standing and nothing to manage', (
    WidgetTester t,
  ) async {
    final Profile p = _elder();

    await _pump(
      t,
      YouScreen(
        profile: p,
        pad: 0,
        onEdit: () {},
        onMembership: () {},
        onSpeaks: () {},
        onSupport: () {},
        onPrivacy: () {},
        onTerms: () {},
        onSignOut: () {},
        onDelete: () {},
        onChanged: () {},
      ),
    );

    expect(find.text('YOUR SPACE IS ACTIVE'), findsOneWidget);
    expect(find.text('Sarah looks after this'), findsOneWidget);
    expect(find.text('Nothing is charged to you, ever.'), findsOneWidget);

    // No price, no renewal, nothing about anyone else's care.
    expect(find.textContaining('₹'), findsNothing);
    expect(find.textContaining('Free until'), findsNothing);
    expect(find.text('FOUNDING MEMBER'), findsNothing);
  });

  testWidgets('the elder space screen has no price and no way to cancel', (
    WidgetTester t,
  ) async {
    final Profile p = _elder();

    await _pump(
      t,
      MembershipScreen(
        profile: p,
        pad: 0,
        elder: true,
        onBack: () {},
        onRenew: () {},
        onCancel: () {},
      ),
    );

    expect(find.text('Your space'), findsOneWidget);
    expect(find.text('Sarah looks after this'), findsOneWidget);
    expect(find.text("WHAT'S INCLUDED"), findsOneWidget);
    expect(find.text('Two Guardian visits a month'), findsOneWidget);
    expect(
      find.text('Sarah arranged this. Nothing is charged to you.'),
      findsOneWidget,
    );

    expect(find.textContaining('₹'), findsNothing);
    expect(find.text('Cancel membership'), findsNothing);
    expect(find.text('Cancel anytime'), findsNothing);
  });

  group('the demo gesture', () {
    Future<void> pumpTap(WidgetTester t, List<String> fired) async {
      await _pump(
        t,
        Center(
          child: DemoTap(
            onDouble: () => fired.add('user'),
            onTriple: () => fired.add('elder'),
            child: const SizedBox(width: 60, height: 60),
          ),
        ),
      );
    }

    testWidgets('two taps opens the family side', (WidgetTester t) async {
      final List<String> fired = <String>[];
      await pumpTap(t, fired);

      await t.tap(find.byType(DemoTap));
      await t.tap(find.byType(DemoTap));
      await t.pump(const Duration(milliseconds: 400));

      expect(fired, <String>['user']);
    });

    testWidgets('three taps opens the elder side', (WidgetTester t) async {
      final List<String> fired = <String>[];
      await pumpTap(t, fired);

      // The third tap must still land inside the window, or the double
      // would have fired already and swallowed it.
      for (int i = 0; i < 3; i++) {
        await t.tap(find.byType(DemoTap));
        await t.pump(const Duration(milliseconds: 60));
      }
      await t.pump(const Duration(milliseconds: 400));

      expect(fired, <String>['elder']);
    });

    testWidgets('one tap does nothing at all', (WidgetTester t) async {
      final List<String> fired = <String>[];
      await pumpTap(t, fired);

      await t.tap(find.byType(DemoTap));
      await t.pump(const Duration(milliseconds: 400));

      expect(fired, isEmpty);
    });

    testWidgets('two taps far apart are two single taps', (
      WidgetTester t,
    ) async {
      final List<String> fired = <String>[];
      await pumpTap(t, fired);

      await t.tap(find.byType(DemoTap));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byType(DemoTap));
      await t.pump(const Duration(milliseconds: 400));

      expect(fired, isEmpty);
    });
  });
}
