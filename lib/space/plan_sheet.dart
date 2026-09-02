import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/cta_button.dart';
import '../auth/widgets/tappable.dart';
import '../theme/fonts.dart';
import '../theme/palette.dart';
import '../theme/sizes.dart';
import 'signal.dart';

Future<String?> openPlanSheet(BuildContext context, Signal signal) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Palette.canvas,
    isScrollControlled: true,
    barrierColor: Palette.ink.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (BuildContext context) => _PlanSheet(signal: signal),
  );
}

class _PlanSheet extends StatelessWidget {
  const _PlanSheet({required this.signal});

  final Signal signal;

  @override
  Widget build(BuildContext context) {
    final Plan plan = signal.plan!;
    final double pad =
        MediaQuery.viewPaddingOf(context).bottom + Sizes.bottomPad;

    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(Sizes.gutter, 12, Sizes.gutter, pad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Palette.track,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: Sizes.blockGap),
            Row(
              children: <Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: signal.tone,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  plan.eyebrow,
                  style: Fonts.eyebrow.copyWith(color: signal.tone),
                ),
              ],
            ),
            const SizedBox(height: Sizes.labelGap + 4),
            Text(plan.title, style: Fonts.sheetTitle),
            const SizedBox(height: 8),
            Text(plan.body, style: Fonts.lead),
            const SizedBox(height: Sizes.blockGap),
            for (final PlanStep s in plan.steps) ...<Widget>[
              _Option(
                label: s.label,
                onTap: () => Navigator.of(context).pop(s.label),
              ),
              const SizedBox(height: Sizes.stackGap - 2),
            ],
            _Option(
              label: 'Speak to agent',
              icon: Icons.graphic_eq_rounded,
              onTap: () => Navigator.of(context).pop('speak'),
            ),
            const SizedBox(height: Sizes.blockGap),
            CtaButton(
              label: plan.commit,
              ready: true,
              onTap: () {
                HapticFeedback.selectionClick();
                Navigator.of(context).pop(plan.commit);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        height: Sizes.optionH,
        padding: const EdgeInsets.symmetric(horizontal: Sizes.fieldPad),
        decoration: BoxDecoration(
          color: Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: Border.all(color: Palette.line),
        ),
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 19, color: Palette.accent),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                label,
                style: Fonts.option,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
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
