import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/widgets/tappable.dart';
import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';
import '../membership.dart';

/// Back row for every screen under You. Takes an optional action on the
/// right — "Save" on the edit screen, nothing anywhere else.
class TopBack extends StatelessWidget {
  const TopBack({
    super.key,
    required this.label,
    required this.onBack,
    this.action,
    this.onAction,
    this.actionOn = true,
  });

  final String label;
  final VoidCallback onBack;
  final String? action;
  final VoidCallback? onAction;
  final bool actionOn;

  @override
  Widget build(BuildContext context) {
    final String? act = action;

    return SizedBox(
      height: Sizes.backH,
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBack,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.arrow_back,
                    size: 18,
                    color: Palette.inkSoft,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: Fonts.back.copyWith(
                      color: Palette.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (act != null)
            Tappable(
              onTap: actionOn ? onAction : null,
              label: act,
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  act,
                  style: Fonts.link.copyWith(
                    fontSize: 16,
                    color: actionOn ? Palette.accent : Palette.inkFaint,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Light / Dark / System, and Slower / Normal / Faster. Same control.
class Segmented extends StatelessWidget {
  const Segmented({
    super.key,
    required this.labels,
    required this.index,
    required this.onPick,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < labels.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: Sizes.stackGap - 4),
          Expanded(
            child: Semantics(
              button: true,
              selected: i == index,
              label: labels[i],
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (i == index) return;
                  HapticFeedback.selectionClick();
                  onPick(i);
                },
                child: AnimatedContainer(
                  duration: Motion.press,
                  curve: Motion.pressCurve,
                  height: Sizes.actH + 4,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? Palette.mintWash : Palette.field,
                    borderRadius: BorderRadius.circular(Sizes.actRadius),
                    border: Border.all(
                      color: i == index ? Palette.mint : Palette.line,
                      width: i == index ? 1.6 : 1,
                    ),
                  ),
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Fonts.option.copyWith(
                      fontWeight: i == index
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: i == index ? Palette.accent : Palette.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A tappable line in a settings list: title, optional second line, an
/// optional value on the right, and a chevron.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.title,
    required this.onTap,
    this.sub,
    this.value,
    this.subTone,
  });

  final String title;
  final VoidCallback onTap;
  final String? sub;
  final String? value;
  final Color? subTone;

  @override
  Widget build(BuildContext context) {
    final String? under = sub;
    final String? side = value;

    return Tappable(
      onTap: onTap,
      label: title,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Fonts.rowTitle.copyWith(fontSize: 17)),
                  if (under != null) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      under,
                      style: Fonts.rowSub.copyWith(
                        color: subTone ?? Palette.gold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (side != null) ...<Widget>[
              const SizedBox(width: 12),
              Text(side, style: Fonts.rowSub),
            ],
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

/// Read answers aloud — the only switch on the tab.
class Switcher extends StatelessWidget {
  const Switcher({super.key, required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: Motion.press,
          curve: Motion.pressCurve,
          width: 50,
          height: 30,
          padding: const EdgeInsets.all(3),
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: on ? Palette.accent : Palette.mute,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Palette.field,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

/// A ticked line in "What's included". `extra` items get a `+` instead —
/// available, but not part of what you already pay for.
class TickLine extends StatelessWidget {
  const TickLine({super.key, required this.perk});

  final Perk perk;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              perk.extra ? Icons.add_rounded : Icons.check_rounded,
              size: 18,
              color: perk.extra ? Palette.inkFaint : Palette.accent,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              perk.title,
              style: Fonts.rowTitle.copyWith(
                fontWeight: FontWeight.w500,
                color: perk.extra ? Palette.inkMuted : Palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled line with an icon and an explanation — what is paused, what is
/// kept, what a promise means.
class NoteLine extends StatelessWidget {
  const NoteLine({super.key, required this.perk, this.tone});

  final Perk perk;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              perk.icon ?? Icons.circle_outlined,
              size: 18,
              color: tone ?? Palette.inkMuted,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(perk.title, style: Fonts.rowTitle),
                if (perk.sub != null) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(perk.sub!, style: Fonts.rowSub),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-width action.
class WideButton extends StatelessWidget {
  const WideButton({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = true,
    this.tone,
    this.ready = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;
  final Color? tone;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final Color ink = tone ?? Palette.ink;

    return Tappable(
      onTap: ready ? onTap : null,
      label: label,
      child: AnimatedContainer(
        duration: Motion.press,
        curve: Motion.pressCurve,
        height: Sizes.fieldH,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled
              ? (ready ? ink : Palette.mute)
              : (tone == null
                    ? Palette.field
                    : ink.withValues(alpha: ready ? 0.08 : 0.04)),
          borderRadius: BorderRadius.circular(Sizes.actRadius),
          border: filled
              ? null
              : Border.all(
                  color: tone == null
                      ? Palette.line
                      : ink.withValues(alpha: 0.35),
                ),
        ),
        child: Text(
          label,
          style: filled
              ? (ready ? Fonts.btn : Fonts.dim)
              : Fonts.option.copyWith(
                  fontWeight: FontWeight.w600,
                  color: tone == null
                      ? Palette.ink
                      : (ready ? ink : Palette.inkFaint),
                ),
        ),
      ),
    );
  }
}

/// Hairline between rows in a list.
class Rule extends StatelessWidget {
  const Rule({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Palette.line,
      child: SizedBox(height: 1, width: double.infinity),
    );
  }
}

/// A tinted panel with a mono eyebrow — used for the membership card, the
/// "in short" summary at the top of a policy, and the urgent notice.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.children,
    this.wash = Palette.mintWash,
    this.edge = Palette.mintEdge,
  });

  final List<Widget> children;
  final Color wash;
  final Color edge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Sizes.cardPad + 4),
      decoration: BoxDecoration(
        color: wash,
        borderRadius: BorderRadius.circular(Sizes.cardRadius + 2),
        border: Border.all(color: edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
