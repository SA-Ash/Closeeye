import 'package:flutter/material.dart';

import '../../auth/widgets/tappable.dart';
import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../care.dart';

/// The small shield beside a name in "Looking after". Tone carries the state,
/// so a lapsed plan is legible from the list without opening anyone.
class CareMark extends StatelessWidget {
  const CareMark({super.key, required this.state, this.size = 24});

  final CareState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color tone = state.tone;
    final bool faint = state == CareState.paused || state == CareState.none;

    return SizedBox(
      width: size,
      height: size,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: tone.withValues(alpha: faint ? 0.35 : 0.55),
            width: 1.2,
          ),
        ),
        child: Icon(
          state == CareState.paused ? Icons.pause_rounded : state.stuckIcon,
          size: size * 0.5,
          color: tone.withValues(alpha: faint ? 0.7 : 1),
        ),
      ),
    );
  }
}

extension on CareState {
  IconData get stuckIcon => switch (this) {
    CareState.overdue || CareState.ended => Icons.priority_high_rounded,
    _ => Icons.shield_outlined,
  };
}

/// A ticked line in "What she gets".
class CheckLine extends StatelessWidget {
  const CheckLine({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.check_rounded, size: 18, color: Palette.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: Fonts.rowTitle.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label on the left, value on the right — the plan and charge rows.
class FactRow extends StatelessWidget {
  const FactRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: Fonts.rowTitle)),
          Text(value, style: Fonts.rowTitle.copyWith(color: Palette.inkSoft)),
        ],
      ),
    );
  }
}

/// Full-width action. Filled for the one thing that costs money or fixes a
/// broken plan; outlined for everything gentler.
class CareButton extends StatelessWidget {
  const CareButton({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = true,
    this.tone,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        height: Sizes.fieldH,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? Palette.ink : Palette.field,
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: filled ? null : Border.all(color: tone ?? Palette.line),
        ),
        child: Text(
          label,
          style: filled
              ? Fonts.btn
              : Fonts.option.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// `Manage her care ›` — sits under a card, above its edge.
class CareLink extends StatelessWidget {
  const CareLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: Fonts.rowTitle.copyWith(fontWeight: FontWeight.w600),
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

/// Back row shared by the care screens. No trash can here — removing someone
/// belongs on their own screen, not inside a billing flow.
class CareBack extends StatelessWidget {
  const CareBack({super.key, required this.label, required this.onBack});

  final String label;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onBack,
      child: SizedBox(
        height: Sizes.backH,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.arrow_back, size: 18, color: Palette.inkSoft),
            const SizedBox(width: 8),
            Text(label, style: Fonts.back),
          ],
        ),
      ),
    );
  }
}
