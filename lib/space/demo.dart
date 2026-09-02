import 'package:flutter/material.dart';

import '../elder/invitation.dart';
import '../you/membership.dart';
import '../family/care.dart';
import '../family/space.dart';
import '../family/kin.dart';
import '../letters/letter.dart';
import '../setup/profile.dart';
import 'member.dart';
import 'presence.dart';
import 'signal.dart';

abstract final class Demo {
  static Member _one(
    String name,
    Kin kin,
    String phone,
    Presence p, {
    String? seen,
  }) {
    return Member(
        name: name,
        kin: kin,
        dial: '+91',
        phone: phone,
        link: 'https://closeeye.app/i/demo',
        invitedAt: DateTime.now().subtract(const Duration(days: 2)),
      )
      ..presence = p
      ..seen = seen;
  }

  static void fill(Profile p) {
    final Member amma = _one('Amma', Kin.mother, '9876543210', Presence.active)
      ..letter = const Duration(seconds: 48)
      ..letterLen = '0:48'
      ..letterAgo = '2 hours ago'
      ..stamp = 'this afternoon'
      ..city = 'Chennai'
      ..since = 'May'
      ..line = 'Voice letter · 2h ago'
      ..note = 'birthday in 3 days'
      ..recent =
          "She's checked in every day this week. Her last Guardian "
          'visit was Tuesday.'
      ..brief =
          'Her birthday is Friday and she left a voice letter two '
          "hours ago that you haven't opened yet."
      ..care = Care(
        state: CareState.active,
        renews: '4 October',
        monthly: 1200,
        guardian: 'Meena',
        guardianSince: 'May',
        lastVisit: '26 August',
        nextVisit: 'Thursday',
      );

    final Member nanna =
        _one('Nanna', Kin.father, '9876543211', Presence.recent, seen: '5h ago')
          ..city = 'Chennai'
          ..since = 'May'
          ..line = 'Checked in five hours ago'
          ..recent =
              'He checked in this morning and again at midday. His last '
              'Guardian visit was a fortnight ago.'
          ..care = Care(
            state: CareState.overdue,
            renews: '5 October',
            monthly: 1200,
            guardian: 'Arun',
            guardianSince: 'June',
            lastVisit: '19 August',
            graceDays: 3,
          );

    final Member gita =
        _one(
            'Gita',
            Kin.aunt,
            '9876543214',
            Presence.recent,
            seen: 'this morning',
          )
          ..city = 'Madurai'
          ..since = 'June'
          ..line = 'Checked in this morning'
          ..recent = "She's checked in every day this week."
          ..care = Care(
            state: CareState.paused,
            until: '1 November',
            pausedSince: '2 September',
            monthly: 2400,
            guardian: 'Meena',
            guardianSince: 'June',
            lastVisit: '21 August',
            note: 'You paused it while she stayed with her son.',
          );

    final Member priya =
        _one(
            'Priya',
            Kin.sister,
            '9876543212',
            Presence.idle,
            seen: 'Yesterday',
          )
          ..city = 'Seattle'
          ..since = 'May'
          ..shift = const Duration(hours: -12, minutes: -30)
          ..headline = 'She shared her arrival in Seattle'
          ..detail = 'You opened it yesterday evening. Nothing new since.'
          ..stamp = 'YESTERDAY 4:12 PM'
          ..line = 'Arrived safely in Seattle'
          ..read = true
          ..recent =
              'Two updates this week, both read. She shares her '
              'location only while travelling.'
          ..care = Care(monthly: 800);

    final Member vijay =
        _one(
            'Vijay uncle',
            Kin.uncle,
            '9876543215',
            Presence.recent,
            seen: 'Yesterday',
          )
          ..city = 'Chennai'
          ..since = 'July'
          ..line = 'Checked in yesterday'
          ..headline = 'He checked in yesterday evening'
          ..detail = 'Nothing since. His Guardian visits go through Priya.'
          ..stamp = 'YESTERDAY 7:40 PM'
          ..recent = 'He checked in yesterday evening.'
          ..care = Care(
            state: CareState.elsewhere,
            by: 'Priya',
            byRole: 'sister',
          );

    final Member lakshmi =
        _one(
            'Lakshmi aunty',
            Kin.aunt,
            '9876543216',
            Presence.recent,
            seen: 'Today',
          )
          ..city = 'Chennai'
          ..since = 'August'
          ..relation = "Amma's neighbour"
          ..line = 'In the circle through Amma'
          ..here = 'Present today'
          ..recent =
              "You see that she's about, nothing more. Her own family "
              'keeps her days.'
          ..care = Care(
            state: CareState.elsewhere,
            by: 'Her own family',
            byRole: 'family',
            inSpace: "Ramesh's space",
          );

    final Member ravi =
        _one('Ravi', Kin.partner, '9876543213', Presence.invited)
          ..city = 'Bangalore'
          ..stamp = '6 DAYS'
          ..line = 'Invited 6 days ago · Remind'
          ..recent =
              'They hold a place in your space. Nothing is shared with '
              'them, and nothing of theirs reaches you.';

    p.members
      ..clear()
      ..addAll(<Member>[nanna, amma, gita, priya, vijay, lakshmi, ravi]);

    final Member ramesh = _one('Ramesh', Kin.uncle, '9876543217', Presence.idle)
      ..city = 'London'
      ..relation = 'Lakshmi aunty’s son'
      ..here = 'London · owner';

    final Member suresh =
        _one('Suresh', Kin.brother, '9876543218', Presence.recent)
          ..city = 'Chennai'
          ..relation = 'Her nephew'
          ..here = 'Present yesterday';

    final Member deepa =
        _one('Deepa', Kin.sister, '9876543219', Presence.recent)
          ..city = 'Pune'
          ..relation = 'Your cousin'
          ..here = 'Present today';

    p.spaces
      ..clear()
      ..addAll(<Space>[
        Space(
          owner: p.name.trim().isEmpty
              ? 'Your'
              : p.name.trim().split(' ').first,
          people: p.members,
          mine: true,
          role: SpaceRole.owner,
        ),
        Space(
          owner: 'Ramesh',
          note: "Lakshmi aunty's family",
          role: SpaceRole.neighbour,
          people: <Member>[lakshmi, ramesh, suresh],
        ),
        Space(
          owner: 'Deepa',
          note: 'Your cousin in Pune',
          role: SpaceRole.relative,
          people: <Member>[deepa],
        ),
      ]);
    p.spaceAt = 0;

    p.signals
      ..clear()
      ..addAll(<Signal>[
        Signal(
          about: amma,
          kind: SignalKind.reminder,
          title: "Amma's birthday is Friday",
          body: 'You usually send flowers',
          accept: 'Arrange it',
          dismiss: 'Not this year',
          plan: const Plan(
            eyebrow: 'REMINDER · FRIDAY 15 AUG',
            title: "Arrange Amma's birthday",
            body:
                'Last year you sent jasmine. Order early and I will '
                'remind you to call in the morning.',
            steps: <PlanStep>[
              PlanStep('Order jasmine again'),
              PlanStep('Draft a note to read out'),
            ],
            commit: 'Set both up',
          ),
        ),
        Signal(
          about: nanna,
          kind: SignalKind.observation,
          title: 'Nanna has mentioned feeling tired',
          body: 'Twice this week, in his check-ins',
          link: 'Ask a Guardian to look in on him',
        ),
      ]);

    final DateTime now = DateTime.now();
    p.threads.clear();

    final Thread all = p.threadFor(null)..unread = 2;
    all.posts.add(
      Letter(
        kind: Post.text,
        mine: false,
        at: now.subtract(const Duration(hours: 4)),
        text: 'Landed, will call tonight',
        title: 'Priya',
      ),
    );

    final Thread hers = p.threadFor(amma)..unread = 1;
    hers.posts.addAll(<Letter>[
      Letter(
        kind: Post.voice,
        mine: false,
        at: now.subtract(const Duration(hours: 2)),
        length: const Duration(minutes: 2, seconds: 14),
      ),
      Letter(
        kind: Post.text,
        mine: false,
        at: now.subtract(const Duration(hours: 2)),
        text: 'The temple has that festival this weekend...',
      ),
      Letter(
        kind: Post.text,
        mine: true,
        at: now.subtract(const Duration(hours: 1)),
        text: "Go! I'll call you after",
      ),
      Letter(
        kind: Post.photo,
        mine: false,
        at: now.subtract(const Duration(minutes: 50)),
        title: 'temple lamps',
        text: 'The lamps they put up for the festival.',
      )..starred = true,
      Letter(
        kind: Post.photo,
        mine: false,
        at: now.subtract(const Duration(minutes: 40)),
        title: 'her garden',
      )..starred = true,
      Letter(
        kind: Post.doc,
        mine: false,
        at: now.subtract(const Duration(days: 2)),
        title: 'Amma-bloodwork-Aug.pdf',
        meta: 'Report · 2 pages · added 2 days ago',
      ),
      Letter(
        kind: Post.doc,
        mine: false,
        at: now.subtract(const Duration(days: 17)),
        title: 'Prescription-Dr-Rao.pdf',
        meta: 'Prescription · 1 page · 12 Aug',
      ),
    ]);

    p
        .threadFor(nanna)
        .posts
        .add(
          Letter(
            kind: Post.text,
            mine: true,
            at: now.subtract(const Duration(days: 1)),
            text: 'Take rest today',
          ),
        );
    p.threadFor(gita);
    p.threadFor(priya);
    p.threadFor(vijay);
    p.threadFor(ravi);

    p.notes
      ..clear()
      ..addAll(const <Note>[
        Note(
          icon: Icons.check_rounded,
          text: 'Priya arrived safely in Seattle',
          when: '2h ago',
        ),
        Note(
          icon: Icons.favorite_border_rounded,
          text: "Amma checked in — she's well",
          when: 'Today',
        ),
      ]);
  }

  /// The other side of the app: what Amma sees. Same Letters and Ask, a
  /// different Home and Family, and someone asking to be let in.
  static void elder(Profile p) {
    p
      ..elder = true
      ..name = 'Amma'
      ..city = 'Chennai'
      ..checkedIn = null
      ..spaceAt = 0;

    final Member sarah =
        _one('Sarah', Kin.daughter, '9876543230', Presence.active)
          ..city = 'New Jersey'
          ..since = 'May'
          ..letter = const Duration(minutes: 1, seconds: 20)
          ..letterLen = '1:20'
          ..letterAgo = '2 hours ago'
          ..line = 'Voice letter · 1:20';

    final Member priya =
        _one('Priya', Kin.daughter, '9876543231', Presence.recent)
          ..city = 'Seattle'
          ..since = 'May'
          ..line = 'Landed safely';

    final Member nanna =
        _one('Nanna', Kin.partner, '9876543232', Presence.active)
          ..relation = 'Husband · here with you'
          ..since = 'May';

    final Member arjun =
        _one('Arjun', Kin.grandson, '9876543233', Presence.recent)
          ..city = 'Bengaluru'
          ..since = 'June'
          ..line = 'Checked in this morning';

    final Member kamala =
        _one('Kamala', Kin.dear, '9876543234', Presence.recent)
          ..city = 'Chennai'
          ..relation = 'Neighbour'
          ..since = 'July';

    p.members
      ..clear()
      ..addAll(<Member>[nanna, sarah, priya, arjun, kamala]);

    p.membership
      ..standing = Standing.active
      ..paidBy = 'Sarah'
      ..renews = '4 October';

    p.spaces
      ..clear()
      ..add(
        Space(
          owner: 'Amma',
          people: p.members,
          mine: true,
          role: SpaceRole.owner,
        ),
      );

    p.invite = Invitation(
      from: 'Ramesh',
      relation: "Lakshmi aunty's son",
      they: 'He',
      city: 'Chennai',
    );

    final DateTime now = DateTime.now();
    p.threads.clear();
    p.signals.clear();
    p.notes.clear();
    p.chats.clear();

    p.threadFor(sarah)
      ..unread = 1
      ..posts.add(
        Letter(
          kind: Post.voice,
          mine: false,
          at: now.subtract(const Duration(hours: 2)),
          length: const Duration(minutes: 1, seconds: 20),
        ),
      );

    p
        .threadFor(null)
        .posts
        .add(
          Letter(
            kind: Post.text,
            mine: false,
            at: now.subtract(const Duration(hours: 4)),
            text: 'Landed safely',
            title: 'Priya',
          ),
        );

    p
        .threadFor(priya)
        .posts
        .add(
          Letter(
            kind: Post.text,
            mine: true,
            at: now.subtract(const Duration(days: 1)),
            text: 'Take care kanna',
          ),
        );
  }
}
