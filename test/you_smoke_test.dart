import 'package:closeeye_family/auth/identity.dart';
import 'package:closeeye_family/setup/profile.dart';
import 'package:closeeye_family/space/billing.dart';
import 'package:closeeye_family/space/demo.dart';
import 'package:closeeye_family/theme/palette.dart';
import 'package:closeeye_family/you/delete_sheet.dart';
import 'package:closeeye_family/you/edit_screen.dart';
import 'package:closeeye_family/you/membership.dart';
import 'package:closeeye_family/you/membership_screen.dart';
import 'package:closeeye_family/you/policy_screen.dart';
import 'package:closeeye_family/you/prefs.dart';
import 'package:closeeye_family/you/renew_screen.dart';
import 'package:closeeye_family/you/restoring_screen.dart';
import 'package:closeeye_family/you/speaks_sheet.dart';
import 'package:closeeye_family/you/support_screen.dart';
import 'package:closeeye_family/you/you_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
  testWidgets('the You tab shows every section', (WidgetTester t) async {
    final Profile p = _profile();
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

    expect(find.text('Sarah Menon'), findsOneWidget);
    expect(find.text('sarah.menon@gmail.com'), findsOneWidget);
    expect(find.text('Free until 12 October'), findsOneWidget);
    expect(find.text('Warm · normal pace'), findsOneWidget);
    for (final String label in <String>[
      'Light',
      'Dark',
      'System',
      'Support',
      'Privacy policy',
      'Terms of use',
      'Sign out',
      'Delete account',
      YouScreen.version,
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
  });

  testWidgets('membership reads free, then paused', (WidgetTester t) async {
    final Profile p = _profile();

    Widget screen() => MembershipScreen(
      profile: p,
      pad: 0,
      onBack: () {},
      onRenew: () {},
      onCancel: () {},
    );

    await _pump(t, screen());
    expect(find.text('Free until 12 October'), findsOneWidget);
    expect(find.text('Two Guardian visits a month'), findsOneWidget);
    expect(find.text('₹1,500 each month'), findsOneWidget);

    p.membership.standing = Standing.ended;
    await _pump(t, screen());
    expect(find.text('Your space is paused'), findsOneWidget);
    expect(find.text('Renew for ₹1,500 a month'), findsOneWidget);
    expect(find.text('WHAT IS PAUSED'), findsOneWidget);
    expect(find.text('WHAT IS KEPT'), findsOneWidget);
    expect(find.textContaining('Nanna, Amma and Gita'), findsOneWidget);
  });

  testWidgets('renew defaults to yearly and hands back', (
    WidgetTester t,
  ) async {
    final Profile p = _profile();
    Term? paid;
    PayWay? via;

    await _pump(
      t,
      RenewScreen(
        membership: p.membership,
        pad: 0,
        onBack: () {},
        onPaid: (Term term, PayWay way) {
          paid = term;
          via = way;
        },
      ),
    );

    expect(find.text('BEST VALUE'), findsOneWidget);
    expect(find.text('Renew · ₹15,000'), findsOneWidget);

    await t.tap(find.text('Monthly'));
    await t.pump();
    expect(find.text('Renew · ₹1,500'), findsOneWidget);

    await t.tap(find.text('Card'));
    await t.pump();
    await t.tap(find.text('Renew · ₹1,500'));
    await t.pump();

    expect(paid, Term.monthly);
    expect(via, PayWay.card);
  });

  testWidgets('restoring runs its three beats', (WidgetTester t) async {
    final Profile p = _profile();
    await _pump(
      t,
      RestoringScreen(
        names: p.circleNames,
        paid: 15000,
        way: PayWay.upi,
        pad: 0,
        email: p.email,
        onDone: () {},
      ),
    );

    expect(find.text('Bringing your space back'), findsOneWidget);
    expect(find.text('₹15,000 · UPI · Google Pay'), findsOneWidget);
    expect(find.text('Nanna, Amma and Gita'), findsOneWidget);

    await t.pump(const Duration(seconds: 4));
    expect(find.text('Back to your space'), findsOneWidget);
  });

  testWidgets('tone changes the sample and its length', (WidgetTester t) async {
    final Profile p = _profile();
    await _pump(
      t,
      Builder(
        builder: (BuildContext c) => Center(
          child: TextButton(
            onPressed: () => openSpeaksSheet(c, p.prefs, () {}),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await t.tap(find.text('open'));
    await t.pumpAndSettle();

    expect(find.textContaining('gentle morning'), findsOneWidget);
    expect(find.text('0:04'), findsOneWidget);

    await t.tap(find.text('Warm'));
    await t.pumpAndSettle();
    expect(find.text('WHEN YOU NEED IT'), findsOneWidget);

    await t.tap(find.text('Brief'));
    await t.pumpAndSettle();
    expect(p.prefs.tone, Tone.brief);
    expect(find.textContaining('Doctor Friday 4:30'), findsOneWidget);
    expect(find.text('0:02'), findsOneWidget);

    await t.tap(find.text('Slower'));
    await t.pumpAndSettle();
    expect(p.prefs.pace, Pace.slower);
    expect(p.prefs.speaks, 'Brief · slower pace');
  });

  testWidgets('delete needs the word typed', (WidgetTester t) async {
    final Profile p = _profile();
    bool? out;

    await _pump(
      t,
      Builder(
        builder: (BuildContext c) => Center(
          child: TextButton(
            onPressed: () async {
              out = await openDeleteSheet(
                c,
                people: p.circleNames,
                voice: p.voiceCount,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await t.tap(find.text('open'));
    await t.pumpAndSettle();

    expect(find.text('Delete your account?'), findsOneWidget);
    expect(find.text('Nanna, Amma and Gita lose this space'), findsOneWidget);

    // Nothing typed yet — the button is inert.
    await t.tap(find.text('Delete account'));
    await t.pumpAndSettle();
    expect(out, isNull);
    expect(find.text('Delete your account?'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'delete');
    await t.pumpAndSettle();
    await t.tap(find.text('Delete account'));
    await t.pumpAndSettle();
    expect(out, isTrue);
  });

  testWidgets('help and legal screens draw', (WidgetTester t) async {
    final Profile p = _profile();

    await _pump(t, SupportScreen(pad: 0, onBack: () {}));
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('care@closeeye.in'), findsOneWidget);
    expect(find.text('How do Guardian visits work?'), findsOneWidget);

    // Questions open in place.
    await t.tap(find.text('Who can see my letters?'));
    await t.pumpAndSettle();
    expect(find.textContaining('Only the people in your space'), findsWidgets);

    await _pump(t, PolicyScreen(doc: privacyDoc, pad: 0, onBack: () {}));
    expect(find.text('IN SHORT'), findsOneWidget);
    expect(find.text('What we keep'), findsOneWidget);

    await _pump(t, PolicyScreen(doc: termsDoc, pad: 0, onBack: () {}));
    expect(find.text('Not for emergencies'), findsOneWidget);

    await _pump(
      t,
      EditScreen(profile: p, pad: 0, onBack: () {}, onSaved: () {}),
    );
    expect(find.text('Change photo'), findsOneWidget);
    expect(find.text('This is how your family sees you.'), findsOneWidget);
    expect(find.text('Signed in with Google.'), findsOneWidget);
  });
}
