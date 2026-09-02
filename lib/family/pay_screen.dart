import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/tappable.dart';
import '../space/billing.dart';
import '../space/member.dart';
import '../space/widgets/pay_bits.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'care.dart';
import 'kin.dart';
import 'widgets/care_bits.dart';

/// Choosing and paying for a plan. One screen for all four reasons someone
/// lands here — starting, renewing, fixing a card, coming back off a pause.
class PayScreen extends StatefulWidget {
  const PayScreen({
    super.key,
    required this.member,
    required this.mode,
    required this.pad,
    required this.onBack,
    required this.onPaid,
  });

  final Member member;
  final PayMode mode;
  final double pad;
  final VoidCallback onBack;

  /// Term chosen and whether it should keep renewing on its own.
  final void Function(Term term, bool auto) onPaid;

  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  /// Starting fresh or coming back from an ended plan, the yearly term is
  /// the one worth landing on. Continuing an existing plan keeps its term.
  late Term _term = widget.mode == PayMode.start || widget.mode == PayMode.renew
      ? Term.yearly
      : widget.member.care.term;
  late bool _auto = widget.member.care.auto;

  Member get _m => widget.member;
  Kin get _kin => _m.kin;
  Care get _care => _m.care;

  int get _price => _term == Term.yearly ? _care.yearly : _care.monthly;

  String get _heading => switch (widget.mode) {
    PayMode.start => 'Look after ${_m.name}',
    PayMode.renew => "Renew ${_m.name}'s care",
    PayMode.payment => 'Update payment',
    PayMode.resume => "Resume ${_m.name}'s care",
  };

  String get _cta => switch (widget.mode) {
    PayMode.start => 'Start ${_kin.owns} care',
    PayMode.renew => 'Renew ${_kin.owns} care',
    PayMode.payment => 'Pay and keep ${_kin.owns} visits',
    PayMode.resume => 'Resume ${_kin.owns} care',
  };

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, widget.pad),
      children: <Widget>[
        CareBack(label: _heading, onBack: widget.onBack),
        const SizedBox(height: Sizes.blockGap - 6),
        _Banner(member: _m, mode: widget.mode),
        const SizedBox(height: Sizes.blockGap + 2),
        Text('CHOOSE ${_kin.their.toUpperCase()} PLAN', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap + 2),
        PlanOption(
          title: 'Monthly',
          sub: 'Billed every month',
          price: rupees(_care.monthly),
          on: _term == Term.monthly,
          onTap: () => _pick(Term.monthly),
        ),
        const SizedBox(height: Sizes.stackGap - 2),
        PlanOption(
          title: 'Yearly',
          sub: '${rupees(_care.yearly ~/ 12)} a month · two months free',
          price: rupees(_care.yearly),
          best: true,
          on: _term == Term.yearly,
          onTap: () => _pick(Term.yearly),
        ),
        const SizedBox(height: Sizes.stackGap),
        _AutoBox(
          on: _auto,
          label: 'Renew automatically, so ${_kin.owns} visits never stop again',
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _auto = !_auto);
          },
        ),
        const SizedBox(height: Sizes.blockGap + 2),
        const Text('PAY WITH', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap + 2),
        const _Method(),
        const SizedBox(height: Sizes.blockGap - 2),
        CareButton(
          label: '$_cta · ${rupees(_price)}',
          onTap: () {
            HapticFeedback.mediumImpact();
            widget.onPaid(_term, _auto);
          },
        ),
        const SizedBox(height: Sizes.helperGap + 6),
        Center(
          child: Text(
            '${_kin.they} is never told what you pay, or that you paused.',
            style: Fonts.footer,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  void _pick(Term t) {
    if (_term == t) return;
    HapticFeedback.selectionClick();
    setState(() => _term = t);
  }
}

/// Why this screen opened, in the person's own situation.
class _Banner extends StatelessWidget {
  const _Banner({required this.member, required this.mode});

  final Member member;
  final PayMode mode;

  @override
  Widget build(BuildContext context) {
    final Kin kin = member.kin;
    final Care care = member.care;

    final (String stamp, String body, CareState tone) = switch (mode) {
      PayMode.renew => (
        'CARE ENDED ${(care.renews ?? '').toUpperCase()}'.trim(),
        '${kin.their} check-ins and letters carried on. Guardian visits '
            'stopped — renew and the next one can be this week.',
        CareState.ended,
      ),
      PayMode.payment => (
        "PAYMENT DIDN'T GO THROUGH",
        '${kin.their} check-ins and letters carry on. Guardian visits pause '
            "on ${care.renews ?? 'the next visit day'} if it hasn't cleared.",
        CareState.overdue,
      ),
      PayMode.resume => (
        'PAUSED UNTIL ${(care.until ?? '').toUpperCase()}'.trim(),
        'Nothing was charged while paused. Resuming starts '
            '${kin.owns} Guardian visits again this week.',
        CareState.paused,
      ),
      PayMode.start => (
        'NEW · ${member.name.toUpperCase()}',
        'Guardian visits and daily check-ins for ${kin.obj}, arranged by '
            'you. ${kin.they} is never told what you pay.',
        CareState.active,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad + 2),
      decoration: BoxDecoration(
        color: tone.wash,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: tone.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(stamp, style: Fonts.eyebrow.copyWith(color: tone.tone)),
          const SizedBox(height: Sizes.labelGap + 2),
          Text(body, style: Fonts.lead.copyWith(color: Palette.inkSoft)),
        ],
      ),
    );
  }
}

class _AutoBox extends StatelessWidget {
  const _AutoBox({required this.on, required this.label, required this.onTap});

  final bool on;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        decoration: BoxDecoration(
          color: on ? Palette.mintWash : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.cardRadius),
          border: Border.all(color: on ? Palette.mintEdge : Palette.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? Palette.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: on ? Palette.accent : Palette.track,
                  width: 1.4,
                ),
              ),
              child: on
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Palette.onInk,
                    )
                  : null,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                label,
                style: Fonts.rowTitle.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A stub until a real payment sheet exists — it still has to say what will
/// be charged and where from.
class _Method extends StatelessWidget {
  const _Method();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        color: Palette.field,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
        border: Border.all(color: Palette.line),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.account_balance_wallet_outlined,
            size: 18,
            color: Palette.inkMuted,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const <Widget>[
                Text('UPI · Google Pay', style: Fonts.rowTitle),
                SizedBox(height: 3),
                Text('Charged the moment you confirm', style: Fonts.rowSub),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
