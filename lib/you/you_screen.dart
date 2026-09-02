import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../setup/profile.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'membership.dart';
import 'prefs.dart';
import 'widgets/you_bits.dart';

/// The You tab. Your account, how the app looks, how it speaks, and the ways
/// out — help, the policies, signing out, and closing the space for good.
class YouScreen extends StatelessWidget {
  const YouScreen({
    super.key,
    required this.profile,
    required this.pad,
    required this.onEdit,
    required this.onMembership,
    required this.onSpeaks,
    required this.onSupport,
    required this.onPrivacy,
    required this.onTerms,
    required this.onSignOut,
    required this.onDelete,
    required this.onChanged,
  });

  final Profile profile;
  final double pad;
  final VoidCallback onEdit;
  final VoidCallback onMembership;
  final VoidCallback onSpeaks;
  final VoidCallback onSupport;
  final VoidCallback onPrivacy;
  final VoidCallback onTerms;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;
  final VoidCallback onChanged;

  static const String version = 'Close Eye v1.0.4';

  Prefs get _p => profile.prefs;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        Sizes.gutter,
        Sizes.stepGapY,
        Sizes.gutter,
        pad,
      ),
      children: <Widget>[
        const Text('YOUR ACCOUNT', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap + 2),
        _Account(profile: profile, onTap: onEdit),
        const SizedBox(height: Sizes.blockGap - 4),
        _Card(
          membership: profile.membership,
          elder: profile.elder,
          onTap: onMembership,
        ),
        const SizedBox(height: Sizes.blockGap + 4),

        const Text('APPEARANCE', style: Fonts.stamp),
        const SizedBox(height: Sizes.blockGap - 8),
        Text('Mode', style: Fonts.rowTitle.copyWith(fontSize: 17)),
        const SizedBox(height: Sizes.labelGap),
        Segmented(
          labels: Mode.values.map((Mode m) => m.label).toList(),
          index: _p.mode.index,
          onPick: (int i) {
            _p.mode = Mode.values[i];
            onChanged();
          },
        ),
        const SizedBox(height: Sizes.blockGap - 4),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Text size',
                style: Fonts.rowTitle.copyWith(fontSize: 17),
              ),
            ),
            Tappable(
              onTap: _p.textScale >= Prefs.maxText
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      _p.textScale = (_p.textScale + 0.1).clamp(
                        Prefs.minText,
                        Prefs.maxText,
                      );
                      onChanged();
                    },
              label: 'Make text larger',
              child: Text(
                'Larger',
                style: Fonts.link.copyWith(
                  fontSize: 15,
                  color: _p.textScale >= Prefs.maxText
                      ? Palette.inkFaint
                      : Palette.accent,
                ),
              ),
            ),
          ],
        ),
        _Sizer(prefs: _p, onChanged: onChanged),
        const SizedBox(height: Sizes.stackGap - 4),
        _Preview(name: _firstName),
        const SizedBox(height: Sizes.blockGap + 4),

        const Text('ASK CLOSE EYE', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap - 4),
        SettingRow(title: 'How it speaks', sub: _p.speaks, onTap: onSpeaks),
        const Rule(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Read answers aloud',
                  style: Fonts.rowTitle.copyWith(fontSize: 17),
                ),
              ),
              Switcher(
                on: _p.readAloud,
                onTap: () {
                  _p.readAloud = !_p.readAloud;
                  onChanged();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: Sizes.blockGap + 2),

        const Text('HELP & LEGAL', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap - 4),
        SettingRow(title: 'Support', value: 'WhatsApp', onTap: onSupport),
        const Rule(),
        SettingRow(title: 'Privacy policy', onTap: onPrivacy),
        const Rule(),
        SettingRow(title: 'Terms of use', onTap: onTerms),
        const SizedBox(height: Sizes.blockGap + 6),

        WideButton(label: 'Sign out', filled: false, onTap: onSignOut),
        const SizedBox(height: Sizes.blockGap - 6),
        Center(
          child: Tappable(
            onTap: onDelete,
            label: 'Delete account',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text(
                'Delete account',
                style: Fonts.option.copyWith(
                  color: Palette.rust,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Sizes.stackGap),
        const Center(child: Text(version, style: Fonts.footer)),
      ],
    );
  }

  String get _firstName {
    for (final Member m in profile.members) {
      if (m.joined) return m.name;
    }
    return profile.members.isEmpty ? 'Amma' : profile.members.first.name;
  }
}

/// Name, address and face. The whole row opens the edit screen — the mock
/// puts a pencil on the avatar, and people aim at the avatar.
class _Account extends StatelessWidget {
  const _Account({required this.profile, required this.onTap});

  final Profile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String name = profile.name.trim().isEmpty
        ? 'Your name'
        : profile.name.trim();

    return Tappable(
      onTap: onTap,
      label: 'Edit your profile',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: Sizes.faceD,
              height: Sizes.faceD,
              child: Stack(
                children: <Widget>[
                  Container(
                    width: Sizes.faceD,
                    height: Sizes.faceD,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Palette.mintWash,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      name[0].toUpperCase(),
                      style: Fonts.person.copyWith(
                        fontSize: 26,
                        color: Palette.accent,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 2,
                    child: Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Palette.ink,
                        shape: BoxShape.circle,
                        border: Border.all(color: Palette.canvas, width: 2),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        size: 10,
                        color: Palette.onInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    style: Fonts.person.copyWith(fontSize: 21),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    profile.email ?? profile.pretty,
                    style: Fonts.rowSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Palette.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}

/// The membership at a glance. Three shapes: still free, paid and running,
/// or lapsed and resting.
class _Card extends StatelessWidget {
  const _Card({
    required this.membership,
    required this.elder,
    required this.onTap,
  });

  final Membership membership;
  final bool elder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Standing s = membership.standing;
    final String? payer = membership.paidBy;

    if (elder) {
      return _ElderCard(standing: s, payer: payer, onTap: onTap);
    }

    final (String stamp, String title, String link) = switch (s) {
      Standing.founding => (
        'FOUNDING MEMBER',
        'Free until ${membership.freeUntil}',
        "See what's included",
      ),
      Standing.active => (
        'MEMBERSHIP',
        'Active · renews ${membership.renews ?? 'monthly'}',
        "See what's included",
      ),
      Standing.ended => (
        'ENDED ${membership.freeUntil.toUpperCase()}',
        'Your space is paused',
        'Bring your space back',
      ),
    };

    return Tappable(
      onTap: onTap,
      label: title,
      child: Container(
        padding: const EdgeInsets.all(Sizes.cardPad + 2),
        decoration: BoxDecoration(
          color: s.wash,
          borderRadius: BorderRadius.circular(Sizes.cardRadius + 2),
          border: Border.all(color: s.edge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  s == Standing.founding
                      ? Icons.star_outline_rounded
                      : Icons.shield_outlined,
                  size: 13,
                  color: s.tone,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    stamp,
                    style: Fonts.eyebrow.copyWith(color: s.tone),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Sizes.stackGap),
            Text(title, style: Fonts.title.copyWith(fontSize: 21)),
            const SizedBox(height: Sizes.stackGap - 4),
            Text(
              '$link →',
              style: Fonts.link.copyWith(
                fontSize: 15,
                color: s == Standing.ended ? Palette.gold : Palette.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What an elder needs to know about the arrangement: that it is running,
/// and who arranged it. No price, no renewal, nothing to cancel.
class _ElderCard extends StatelessWidget {
  const _ElderCard({
    required this.standing,
    required this.payer,
    required this.onTap,
  });

  final Standing standing;
  final String? payer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool running = standing != Standing.ended;

    return Tappable(
      onTap: onTap,
      label: 'What your family has arranged',
      child: Container(
        padding: const EdgeInsets.all(Sizes.cardPad + 2),
        decoration: BoxDecoration(
          color: running ? Palette.mintWash : Palette.amber,
          borderRadius: BorderRadius.circular(Sizes.cardRadius + 2),
          border: Border.all(
            color: running ? Palette.mintEdge : Palette.amberEdge,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.shield_outlined,
                  size: 13,
                  color: running ? Palette.dot : Palette.gold,
                ),
                const SizedBox(width: 7),
                Text(
                  running ? 'YOUR SPACE IS ACTIVE' : 'YOUR SPACE IS RESTING',
                  style: Fonts.eyebrow.copyWith(
                    color: running ? Palette.dot : Palette.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Sizes.stackGap),
            Text(
              payer == null
                  ? 'Your family looks after this'
                  : '$payer looks after this',
              style: Fonts.title.copyWith(fontSize: 21),
            ),
            const SizedBox(height: Sizes.stackGap - 4),
            Text(
              running
                  ? 'Nothing is charged to you, ever.'
                  : "It will come back when they're ready.",
              style: Fonts.lead.copyWith(color: Palette.inkSoft),
            ),
            const SizedBox(height: Sizes.stackGap - 4),
            Text(
              "See what's included →",
              style: Fonts.link.copyWith(
                fontSize: 15,
                color: running ? Palette.accent : Palette.gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sizer extends StatelessWidget {
  const _Sizer({required this.prefs, required this.onChanged});

  final Prefs prefs;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          'A',
          style: Fonts.rowTitle.copyWith(fontSize: 13, color: Palette.inkMuted),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: Palette.accent,
              inactiveTrackColor: Palette.track,
              thumbColor: Palette.accent,
              overlayColor: Palette.accent.withValues(alpha: 0.10),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              trackShape: const RectangularSliderTrackShape(),
            ),
            child: Slider(
              value: prefs.textScale,
              min: Prefs.minText,
              max: Prefs.maxText,
              divisions: 9,
              onChanged: (double v) {
                prefs.textScale = v;
                onChanged();
              },
              onChangeEnd: (_) => HapticFeedback.selectionClick(),
            ),
          ),
        ),
        Text(
          'A',
          style: Fonts.rowTitle.copyWith(fontSize: 22, color: Palette.inkMuted),
        ),
      ],
    );
  }
}

/// Shows the chosen size against a sentence people actually read here.
class _Preview extends StatelessWidget {
  const _Preview({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Sizes.cardPad),
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('PREVIEW', style: Fonts.stamp),
          const SizedBox(height: Sizes.labelGap),
          Text.rich(
            TextSpan(
              style: Fonts.rowTitle.copyWith(fontSize: 17),
              children: <InlineSpan>[
                TextSpan(text: '$name '),
                const TextSpan(
                  text: 'checked in',
                  style: TextStyle(color: Palette.accent),
                ),
                const TextSpan(text: ' this morning.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
