import 'package:flutter/material.dart';

import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'membership.dart';
import 'widgets/you_bits.dart';

@immutable
class Clause {
  const Clause(this.heading, this.body);

  final String heading;
  final String body;
}

/// Privacy and Terms are the same shape: a plain-language summary, some
/// promises, then the sections. Written to be read, not signed.
@immutable
class Doc {
  const Doc({
    required this.title,
    required this.updated,
    required this.short,
    required this.clauses,
    this.promises = const <Perk>[],
    this.promisesLabel,
    this.warm = true,
  });

  final String title;
  final String updated;
  final String short;
  final List<Clause> clauses;
  final List<Perk> promises;
  final String? promisesLabel;

  /// Mint for the promise we are glad to make; plain for the one that is
  /// mostly a limit.
  final bool warm;
}

const String _updated = 'Last updated 14 August 2026';

const Doc privacyDoc = Doc(
  title: 'Privacy policy',
  updated: _updated,
  short:
      'What your family shares with you stays between you. We do not sell '
      'it, mine it, or show it to anyone else.',
  promisesLabel: 'OUR PROMISES',
  promises: <Perk>[
    Perk(
      'Letters stay in your circle',
      sub:
          'Voice letters, photos and messages are visible only to the '
          'people in your space.',
      icon: Icons.lock_outline_rounded,
    ),
    Perk(
      'Check-ins are a feeling, not a location',
      sub:
          'We never track where anyone is. A check-in is what they chose '
          'to say.',
      icon: Icons.visibility_outlined,
    ),
    Perk(
      'Never sold, never advertised',
      sub:
          'No data brokers, no ad networks, no third-party analytics on '
          'your content.',
      icon: Icons.block_outlined,
    ),
  ],
  clauses: <Clause>[
    Clause(
      'What we keep',
      'Your name, phone number and email; the letters, photos and reports in '
          'your space; and the settings on this screen. That is the whole '
          'list.',
    ),
    Clause(
      'What never leaves the phone',
      'Recordings are kept on your device until you choose to send them. How '
          'a voice sounds is measured on the phone and stays there — the '
          'measurements are never uploaded, and neither is the audio.',
    ),
    Clause(
      'What your family sees',
      'Only what you share with them, and only for as long as you share it. '
          'Removing someone stops it immediately, and they are not told.',
    ),
    Clause(
      'Deleting your space',
      'Deleting your account erases the letters, photos and reports in it '
          'within thirty days, on every device that held them. It cannot be '
          'undone.',
    ),
    Clause(
      'Reaching us about this',
      'Write to care@closeeye.in and a person will answer. You can ask for a '
          'copy of everything we hold, or ask us to erase it.',
    ),
  ],
);

const Doc termsDoc = Doc(
  title: 'Terms of use',
  updated: _updated,
  warm: false,
  short:
      'Close Eye helps you stay close to your family. It is not a medical '
      'service, and it is not an emergency line.',
  clauses: <Clause>[
    Clause(
      'Using Close Eye',
      'You must be 18 or older to open a space. Invite only people who want '
          'to be here — anyone can leave, or ask to be removed, at any time.',
    ),
    Clause(
      'Guardian visits',
      'Guardians are trained companions, not nurses or doctors. They visit, '
          'keep company, help with errands, and write you a note. They do not '
          'give medical advice or administer medication.',
    ),
    Clause(
      'Not for emergencies',
      'Close Eye does not replace emergency services and never stands '
          'between you and them. In an emergency, call your local emergency '
          'number first, then tell us.',
    ),
    Clause(
      'What Close Eye says',
      'Close Eye reports what someone said and how they have been, in their '
          'own words. It does not diagnose, does not name conditions, and '
          'does not give medical advice.',
    ),
    Clause(
      'Paying',
      'Membership covers your whole space. A care plan covers one person\'s '
          'Guardian visits. Both are charged in advance and can be paused or '
          'cancelled at any time — the person they are for is never told what '
          'you pay.',
    ),
    Clause(
      'Ending',
      'You can close your space whenever you like. We may close an account '
          'that is used to harass or endanger someone in it.',
    ),
  ],
);

class PolicyScreen extends StatelessWidget {
  const PolicyScreen({
    super.key,
    required this.doc,
    required this.pad,
    required this.onBack,
  });

  final Doc doc;
  final double pad;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, pad),
      children: <Widget>[
        TopBack(label: doc.title, onBack: onBack),
        const SizedBox(height: 2),
        Text(doc.updated, style: Fonts.footer),
        const SizedBox(height: Sizes.blockGap - 6),
        Panel(
          wash: doc.warm ? Palette.mintWash : Palette.field,
          edge: doc.warm ? Palette.mintEdge : Palette.line,
          children: <Widget>[
            Text(
              'IN SHORT',
              style: Fonts.eyebrow.copyWith(
                color: doc.warm ? Palette.accent : Palette.inkFaint,
              ),
            ),
            const SizedBox(height: Sizes.labelGap + 2),
            Text(
              doc.short,
              style: Fonts.rowTitle.copyWith(fontSize: 17, height: 1.45),
            ),
          ],
        ),
        if (doc.promises.isNotEmpty) ...<Widget>[
          const SizedBox(height: Sizes.blockGap),
          Text(doc.promisesLabel ?? 'OUR PROMISES', style: Fonts.stamp),
          const SizedBox(height: Sizes.labelGap - 2),
          for (int i = 0; i < doc.promises.length; i++) ...<Widget>[
            if (i > 0) const Rule(),
            NoteLine(perk: doc.promises[i], tone: Palette.accent),
          ],
        ],
        const SizedBox(height: Sizes.blockGap),
        for (final Clause c in doc.clauses) ...<Widget>[
          Text(c.heading, style: Fonts.title.copyWith(fontSize: 19)),
          const SizedBox(height: Sizes.labelGap),
          Text(c.body, style: Fonts.body.copyWith(fontSize: 16)),
          const SizedBox(height: Sizes.blockGap),
        ],
      ],
    );
  }
}
