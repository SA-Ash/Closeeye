import 'package:flutter/material.dart';

import '../../auth/widgets/tappable.dart';
import '../../space/billing.dart';
import '../../space/member.dart';
import '../../space/widgets/dashed_box.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../care.dart';
import '../kin.dart';
import 'care_bits.dart';

/// The care block on a person's screen. One card, six shapes — the state is
/// carried by tone and by the one action that makes sense in it.
class CareCard extends StatelessWidget {
  const CareCard({
    super.key,
    required this.member,
    required this.onManage,
    required this.onPay,
  });

  final Member member;
  final VoidCallback onManage;
  final ValueChanged<PayMode> onPay;

  Kin get kin => member.kin;
  Care get care => member.care;

  @override
  Widget build(BuildContext context) {
    return switch (care.state) {
      CareState.active => _Shell(
        state: care.state,
        children: <Widget>[
          _Head(
            state: care.state,
            title: 'Active',
            aside: care.renewsShort == null
                ? null
                : 'Renews ${care.renewsShort}',
          ),
          const SizedBox(height: Sizes.stackGap - 2),
          Text(
            'Two Guardian visits a month, daily check-ins, and hospital '
            'accompaniment when ${kin.lower} needs it.',
            style: Fonts.lead.copyWith(color: Palette.inkSoft),
          ),
          const SizedBox(height: Sizes.stackGap - 2),
          const Hairline(),
          CareLink(label: 'Manage ${kin.owns} care', onTap: onManage),
        ],
      ),
      CareState.overdue => _Shell(
        state: care.state,
        children: <Widget>[
          _Head(state: care.state, title: "Payment didn't go through"),
          const SizedBox(height: Sizes.stackGap - 2),
          Text(
            '${kin.their} check-ins and letters carry on. Guardian visits '
            'pause on ${care.renews ?? 'the next visit day'} if it '
            "hasn't cleared.",
            style: Fonts.lead.copyWith(color: Palette.inkSoft),
          ),
          const SizedBox(height: Sizes.blockGap - 4),
          CareButton(
            label: 'Update payment',
            onTap: () => onPay(PayMode.payment),
          ),
          const SizedBox(height: Sizes.stackGap - 4),
          const Hairline(),
          CareLink(label: 'Manage ${kin.owns} care', onTap: onManage),
        ],
      ),
      CareState.paused => _Shell(
        state: care.state,
        children: <Widget>[
          _Head(
            state: care.state,
            title: 'Paused',
            aside: care.untilShort == null ? null : 'Until ${care.untilShort}',
          ),
          const SizedBox(height: Sizes.stackGap - 2),
          Text(
            care.note == null
                ? 'Nothing is charged while paused.'
                : '${care.note} Nothing is charged while paused.',
            style: Fonts.lead.copyWith(color: Palette.inkSoft),
          ),
          const SizedBox(height: Sizes.blockGap - 4),
          CareButton(
            label: 'Resume ${kin.owns} care',
            filled: false,
            tone: Palette.amberEdge,
            onTap: () => onPay(PayMode.resume),
          ),
        ],
      ),
      CareState.ended => _Shell(
        state: care.state,
        children: <Widget>[
          _Head(
            state: care.state,
            title: 'Care ended',
            aside: care.renewsShort,
          ),
          const SizedBox(height: Sizes.stackGap - 2),
          Text(
            '${kin.their} check-ins and letters carried on. Guardian visits '
            'stopped — renew and the next one can be this week.',
            style: Fonts.lead.copyWith(color: Palette.inkSoft),
          ),
          const SizedBox(height: Sizes.blockGap - 4),
          CareButton(
            label: 'Renew ${kin.owns} care',
            onTap: () => onPay(PayMode.renew),
          ),
        ],
      ),
      CareState.elsewhere => _Shell(
        state: care.state,
        children: <Widget>[
          _Head(
            state: care.state,
            title: '${care.by ?? 'Someone else'} looks after this',
          ),
          const SizedBox(height: Sizes.stackGap - 2),
          Text(
            'Guardian visits are arranged by your ${care.byRole ?? 'family'}. '
            "You'll see ${kin.owns} visit notes here.",
            style: Fonts.lead.copyWith(color: Palette.inkSoft),
          ),
        ],
      ),
      CareState.none => DashedBox(
        radius: Sizes.cardRadius,
        child: Padding(
          padding: const EdgeInsets.all(Sizes.cardPad + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.shield_outlined,
                    size: 17,
                    color: Palette.inkFaint,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'No care plan',
                    style: Fonts.cardTitle.copyWith(color: Palette.inkSoft),
                  ),
                ],
              ),
              const SizedBox(height: Sizes.stackGap - 2),
              Text(
                "${kin.they}'s in your circle, not under your care. Add a "
                "plan if you'd like Guardian visits and daily check-ins for "
                '${kin.obj} too.',
                style: Fonts.lead,
              ),
              const SizedBox(height: Sizes.blockGap - 6),
              _Offer(
                name: member.name,
                monthly: care.monthly,
                onTap: () => onPay(PayMode.start),
              ),
            ],
          ),
        ),
      ),
    };
  }
}

class _Offer extends StatelessWidget {
  const _Offer({
    required this.name,
    required this.monthly,
    required this.onTap,
  });

  final String name;
  final int monthly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: 'Look after $name too',
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
        decoration: BoxDecoration(
          color: Palette.mintWash,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Look after $name too', style: Fonts.rowTitle),
                  const SizedBox(height: 3),
                  Text(
                    'Guardian visits and check-ins · '
                    '${rupees(monthly)} a month',
                    style: Fonts.rowSub,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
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

class _Head extends StatelessWidget {
  const _Head({required this.state, required this.title, this.aside});

  final CareState state;
  final String title;
  final String? aside;

  @override
  Widget build(BuildContext context) {
    final String? side = aside;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: state.tone,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(title, style: Fonts.cardTitle.copyWith(fontSize: 17.5)),
        ),
        if (side != null) ...<Widget>[
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(side, style: Fonts.rowSub),
          ),
        ],
      ],
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.state, required this.children});

  final CareState state;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad + 2),
      decoration: BoxDecoration(
        color: state.wash,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: state.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// Divider inside a tinted card — softer than `Hair` so it reads on a wash.
class Hairline extends StatelessWidget {
  const Hairline({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: Palette.ink.withValues(alpha: 0.07));
  }
}
