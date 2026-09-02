import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../space/billing.dart';
import '../space/widgets/pay_bits.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'membership.dart';
import 'widgets/you_bits.dart';

/// Bringing a lapsed space back. The plan, the way to pay, one button.
class RenewScreen extends StatefulWidget {
  const RenewScreen({
    super.key,
    required this.membership,
    required this.pad,
    required this.onBack,
    required this.onPaid,
  });

  final Membership membership;
  final double pad;
  final VoidCallback onBack;
  final void Function(Term term, PayWay way) onPaid;

  @override
  State<RenewScreen> createState() => _RenewScreenState();
}

class _RenewScreenState extends State<RenewScreen> {
  Term _term = Term.yearly;
  PayWay _way = PayWay.upi;

  Membership get _m => widget.membership;

  int get _price => _term == Term.yearly ? _m.yearly : _m.monthly;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(Sizes.gutter, 8, Sizes.gutter, widget.pad),
      children: <Widget>[
        TopBack(label: 'Renew membership', onBack: widget.onBack),
        const SizedBox(height: Sizes.blockGap - 8),
        Text(
          'Your space resumes the moment this goes through — the same '
          'people, the same letters.',
          style: Fonts.lead.copyWith(color: Palette.inkSoft),
        ),
        const SizedBox(height: Sizes.blockGap),
        const Text('CHOOSE A PLAN', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap + 2),
        PlanOption(
          title: 'Monthly',
          sub: 'Billed every month',
          price: rupees(_m.monthly),
          on: _term == Term.monthly,
          onTap: () => _pick(Term.monthly),
        ),
        const SizedBox(height: Sizes.stackGap - 2),
        PlanOption(
          title: 'Yearly',
          sub: '${rupees(_m.yearly ~/ 12)} a month · two months free',
          price: rupees(_m.yearly),
          best: true,
          on: _term == Term.yearly,
          onTap: () => _pick(Term.yearly),
        ),
        const SizedBox(height: Sizes.blockGap),
        const Text('PAY WITH', style: Fonts.stamp),
        const SizedBox(height: Sizes.labelGap - 6),
        for (int i = 0; i < PayWay.values.length; i++) ...<Widget>[
          if (i > 0) const Rule(),
          PickRow(
            label: PayWay.values[i].label,
            sub: PayWay.values[i].sub,
            icon: PayWay.values[i].icon,
            on: _way == PayWay.values[i],
            onTap: () {
              if (_way == PayWay.values[i]) return;
              HapticFeedback.selectionClick();
              setState(() => _way = PayWay.values[i]);
            },
          ),
        ],
        const SizedBox(height: Sizes.blockGap),
        WideButton(
          label: 'Renew · ${rupees(_price)}',
          onTap: () {
            HapticFeedback.mediumImpact();
            widget.onPaid(_term, _way);
          },
        ),
        const SizedBox(height: Sizes.helperGap + 4),
        const Center(
          child: Text(
            'Cancel anytime. No charge after you cancel.',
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
