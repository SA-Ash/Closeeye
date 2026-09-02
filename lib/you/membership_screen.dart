import 'package:flutter/material.dart';

import '../auth/widgets/tappable.dart';
import '../setup/profile.dart';
import '../space/billing.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'membership.dart';
import 'widgets/you_bits.dart';

/// What the membership is, what it covers, and — when it has lapsed — what
/// has stopped and what is still safely here.
class MembershipScreen extends StatelessWidget {
  const MembershipScreen({
    super.key,
    required this.profile,
    required this.pad,
    required this.onBack,
    required this.onRenew,
    required this.onCancel,
    this.elder = false,
  });

  final Profile profile;
  final double pad;
  final VoidCallback onBack;
  final VoidCallback onRenew;
  final VoidCallback onCancel;

  /// An elder sees the arrangement, not the account: no price, no renewal,
  /// no way to cancel something they did not set up.
  final bool elder;

  Membership get _m => profile.membership;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, pad),
      children: <Widget>[
        TopBack(
          label: elder ? 'Your space' : 'Your membership',
          onBack: onBack,
        ),
        const SizedBox(height: Sizes.blockGap - 6),
        Panel(
          wash: _m.standing.wash,
          edge: _m.standing.edge,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  _m.standing == Standing.ended
                      ? Icons.pause_circle_outline_rounded
                      : Icons.star_outline_rounded,
                  size: 13,
                  color: _m.standing.tone,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    _stamp,
                    style: Fonts.eyebrow.copyWith(color: _m.standing.tone),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Sizes.stackGap + 2),
            Text(_title, style: Fonts.title.copyWith(fontSize: 23)),
            const SizedBox(height: Sizes.stackGap - 2),
            Text(_body, style: Fonts.lead.copyWith(color: Palette.inkSoft)),
          ],
        ),
        if (elder) ...<Widget>[
          const SizedBox(height: Sizes.blockGap + 2),
          const Text("WHAT'S INCLUDED", style: Fonts.stamp),
          const SizedBox(height: Sizes.labelGap - 4),
          for (int i = 0; i < included.length; i++) ...<Widget>[
            if (i > 0) const Rule(),
            TickLine(perk: included[i]),
          ],
          const SizedBox(height: Sizes.blockGap),
          Center(
            child: Text(
              _m.paidBy == null
                  ? 'Your family arranged this. Nothing is charged to you.'
                  : '${_m.paidBy} arranged this. Nothing is charged to you.',
              style: Fonts.footer,
              textAlign: TextAlign.center,
            ),
          ),
        ] else if (_m.standing == Standing.ended) ...<Widget>[
          const SizedBox(height: Sizes.blockGap - 2),
          WideButton(
            label: 'Renew for ${rupees(_m.monthly)} a month',
            onTap: onRenew,
          ),
          const SizedBox(height: Sizes.helperGap + 4),
          const Center(
            child: Text(
              'Everything returns the moment you do. Cancel anytime.',
              style: Fonts.footer,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: Sizes.blockGap),
          const Text('WHAT IS PAUSED', style: Fonts.stamp),
          const SizedBox(height: Sizes.labelGap - 2),
          for (final Perk p in paused) NoteLine(perk: p, tone: Palette.gold),
          const SizedBox(height: Sizes.blockGap - 4),
          const Text('WHAT IS KEPT', style: Fonts.stamp),
          const SizedBox(height: Sizes.labelGap - 2),
          NoteLine(
            perk: Perk(
              profile.voiceCount == 0
                  ? 'Every letter and photo'
                  : '${profile.voiceCount} voice '
                        '${profile.voiceCount == 1 ? 'letter' : 'letters'} '
                        'and every photo',
              sub: 'Nothing is deleted while the space rests',
              icon: Icons.graphic_eq_rounded,
            ),
            tone: Palette.accent,
          ),
          for (final Perk p in kept.skip(1))
            NoteLine(perk: p, tone: Palette.accent),
        ] else ...<Widget>[
          const SizedBox(height: Sizes.blockGap + 2),
          const Text("WHAT'S INCLUDED", style: Fonts.stamp),
          const SizedBox(height: Sizes.labelGap - 4),
          for (int i = 0; i < included.length; i++) ...<Widget>[
            if (i > 0) const Rule(),
            TickLine(perk: included[i]),
          ],
          const SizedBox(height: Sizes.blockGap),
          Text(
            _m.standing == Standing.founding
                ? 'AFTER ${_m.freeUntil.toUpperCase()}'
                : 'THIS MEMBERSHIP',
            style: Fonts.stamp,
          ),
          const SizedBox(height: Sizes.labelGap),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${rupees(_m.priceOf)} each '
                  '${_m.term == Term.yearly ? 'year' : 'month'}',
                  style: Fonts.rowTitle.copyWith(fontSize: 18),
                ),
              ),
              const Text('Cancel anytime', style: Fonts.rowSub),
            ],
          ),
          const SizedBox(height: Sizes.blockGap + 4),
          Center(
            child: Tappable(
              onTap: onCancel,
              label: 'Cancel membership',
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                child: Text(
                  'Cancel membership',
                  style: Fonts.option.copyWith(
                    color: Palette.rust,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  String get _stamp {
    if (elder) {
      return _m.running ? 'YOUR SPACE IS ACTIVE' : 'YOUR SPACE IS RESTING';
    }
    return _paid;
  }

  String get _paid => switch (_m.standing) {
    Standing.founding => 'FOUNDING MEMBER',
    Standing.active => 'MEMBERSHIP',
    Standing.ended => 'ENDED ${_m.freeUntil.toUpperCase()}',
  };

  String get _title {
    if (elder) {
      return _m.paidBy == null
          ? 'Your family looks after this'
          : '${_m.paidBy} looks after this';
    }
    return _paidTitle;
  }

  String get _paidTitle => switch (_m.standing) {
    Standing.founding => 'Free until ${_m.freeUntil}',
    Standing.active => 'Active · renews ${_m.renews ?? 'monthly'}',
    Standing.ended => 'Your space is paused',
  };

  String get _body {
    if (elder) {
      return _m.running
          ? 'Everything here is paid for by your family. You are never '
                'charged, and you never have to think about it.'
          : 'Your letters and everyone in your space are still here. It '
                'will come back when your family is ready.';
    }
    return _paidBody;
  }

  String get _paidBody => switch (_m.standing) {
    Standing.founding =>
      'You joined in the first ten families. Nothing is charged before then.',
    Standing.active =>
      'Everyone in your space is covered. Cancel or change it any time — '
          'no one else is told.',
    Standing.ended =>
      'Nothing has been deleted. ${profile.circleNames} are still here — the space is simply '
          'resting until you renew.',
  };
}
