import 'package:flutter/material.dart';

import '../auth/widgets/tappable.dart';
import '../space/billing.dart';
import '../space/member.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'care.dart';
import 'kin.dart';
import 'widgets/bits.dart';
import 'widgets/care_bits.dart';

/// What the plan is, what it buys, and what it costs. Reached from
/// "Manage her care" on the person screen.
class CareScreen extends StatelessWidget {
  const CareScreen({
    super.key,
    required this.member,
    required this.index,
    required this.pad,
    required this.onBack,
    required this.onPay,
    required this.onPause,
    required this.onCancel,
  });

  final Member member;
  final int index;
  final double pad;
  final VoidCallback onBack;
  final ValueChanged<PayMode> onPay;
  final VoidCallback onPause;
  final VoidCallback onCancel;

  Kin get kin => member.kin;
  Care get care => member.care;

  /// The mono line above the headline — the fact, dated.
  String get _stamp => switch (care.state) {
    CareState.active => 'ACTIVE · RENEWS ${(care.renews ?? '').toUpperCase()}',
    CareState.overdue => "PAYMENT DIDN'T GO THROUGH",
    CareState.paused =>
      'PAUSED SINCE ${(care.pausedSince ?? care.until ?? '').toUpperCase()}',
    CareState.ended => 'ENDED ${(care.renews ?? '').toUpperCase()}',
    _ => 'NO CARE PLAN',
  }.trim();

  /// The headline says what state it is in, in words that do not frighten.
  String get _title => switch (care.state) {
    CareState.active => '${kin.their} care is running',
    CareState.overdue => '${kin.their} care needs a card',
    CareState.paused => '${kin.their} care is resting, not ended',
    CareState.ended => '${kin.their} care has ended',
    _ => 'No care plan',
  };

  String get _body => switch (care.state) {
    CareState.paused =>
      '${care.note ?? 'You paused it.'} Letters and check-ins run on — only '
          "Guardian visits are on hold, and you aren't charged.",
    CareState.overdue =>
      '${kin.their} check-ins and letters carry on. Guardian visits stop in '
          '${care.graceDays} ${care.graceDays == 1 ? 'day' : 'days'} unless '
          'the payment clears.',
    CareState.ended =>
      'Guardian visits stopped. ${kin.their} check-ins and letters carried '
          'on, and ${kin.lower} was never told.',
    _ =>
      '${rupees(care.priceOf)} a ${care.term == Term.yearly ? 'year' : 'month'}'
          ', charged to your card. Cancel or pause any time — '
          '${kin.lower} is never told.',
  };

  String? get _foot => switch (care.state) {
    CareState.paused => 'Visits restart within two days of resuming',
    CareState.overdue => 'Nothing else about ${kin.owns} days changes',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final String? foot = _foot;

    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, pad),
      children: <Widget>[
        CareBack(label: "${member.name}'s care", onBack: onBack),
        const SizedBox(height: Sizes.stackGap - 2),
        // Whose plan this is, said once, so the rest of the screen can be
        // about the plan rather than about them.
        Row(
          children: <Widget>[
            Face(member: member, index: index, size: Sizes.rowFace - 6),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.name,
                    style: Fonts.rowTitle.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 2),
                  Text(member.place, style: Fonts.rowSub),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Sizes.blockGap - 4),
        Container(
          padding: const EdgeInsets.all(Sizes.cardPad + 4),
          decoration: BoxDecoration(
            color: care.state.wash,
            borderRadius: BorderRadius.circular(Sizes.cardRadius + 2),
            border: Border.all(color: care.state.edge),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(_glyph, size: 13, color: care.state.tone),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      _stamp,
                      style: Fonts.eyebrow.copyWith(color: care.state.tone),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sizes.stackGap + 2),
              Text(_title, style: Fonts.title.copyWith(fontSize: 21)),
              const SizedBox(height: Sizes.stackGap - 2),
              Text(_body, style: Fonts.lead.copyWith(color: Palette.inkSoft)),
            ],
          ),
        ),
        const SizedBox(height: Sizes.blockGap - 4),
        ..._actions(),
        if (foot != null) ...<Widget>[
          const SizedBox(height: Sizes.helperGap + 4),
          Center(
            child: Text(foot, style: Fonts.footer, textAlign: TextAlign.center),
          ),
        ],
        const SizedBox(height: Sizes.blockGap),
        Text('${kin.their.toUpperCase()} CARE PLAN', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap - 4),
        FactRow(
          label: 'Guardian visits',
          value: care.visits == 2 ? 'Two a month' : '${care.visits} a month',
        ),
        if (care.guardian != null) ...<Widget>[
          const Hair(),
          FactRow(
            label: '${kin.their} Guardian',
            value: care.guardianSince == null
                ? care.guardian!
                : '${care.guardian} · since ${care.guardianSince}',
          ),
        ],
        if (care.lastVisit != null) ...<Widget>[
          const Hair(),
          FactRow(label: 'Last visit', value: care.lastVisit!),
        ],
        const Hair(),
        FactRow(
          label: care.term == Term.yearly ? 'Yearly' : 'Monthly',
          value: rupees(care.priceOf),
        ),
        const Hair(),
        FactRow(
          label: care.state == CareState.paused ? 'Resumes' : 'Next charge',
          value:
              (care.state == CareState.paused ? care.until : care.renews) ??
              '—',
        ),
        const SizedBox(height: Sizes.blockGap),
        ..._quiet(),
        const SizedBox(height: Sizes.stackGap),
        Center(
          child: Text(
            '${kin.they} is never told what you pay, or that you paused.',
            style: Fonts.footer,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  IconData get _glyph => switch (care.state) {
    CareState.paused => Icons.pause_rounded,
    CareState.overdue || CareState.ended => Icons.priority_high_rounded,
    _ => Icons.shield_outlined,
  };

  /// The one thing this state is asking for, priced where money is involved.
  List<Widget> _actions() => switch (care.state) {
    CareState.active => <Widget>[
      CareButton(
        label: 'Pause ${kin.owns} care',
        filled: false,
        onTap: onPause,
      ),
    ],
    CareState.overdue => <Widget>[
      CareButton(
        label: 'Update payment · ${rupees(care.priceOf)}',
        onTap: () => onPay(PayMode.payment),
      ),
    ],
    CareState.paused => <Widget>[
      CareButton(
        label: 'Resume ${kin.owns} care · ${rupees(care.monthly)} a month',
        onTap: () => onPay(PayMode.resume),
      ),
    ],
    CareState.ended => <Widget>[
      CareButton(
        label: 'Renew ${kin.owns} care',
        onTap: () => onPay(PayMode.renew),
      ),
    ],
    _ => <Widget>[
      CareButton(
        label: 'Look after ${member.name}',
        onTap: () => onPay(PayMode.start),
      ),
    ],
  };

  List<Widget> _quiet() => care.state == CareState.ended
      ? const <Widget>[]
      : <Widget>[_Quiet(label: 'Cancel ${kin.owns} care', onTap: onCancel)];
}

/// The way out of a plan. Present, never loud.
class _Quiet extends StatelessWidget {
  const _Quiet({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: SizedBox(
        height: Sizes.actH,
        child: Center(
          child: Text(
            label,
            style: Fonts.option.copyWith(
              color: Palette.rust,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
