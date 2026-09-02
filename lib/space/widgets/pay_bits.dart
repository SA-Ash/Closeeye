import 'package:flutter/material.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

/// A radio mark. Used for a plan, and for a way to pay.
class PickDot extends StatelessWidget {
  const PickDot({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: on ? Palette.accent : Palette.track,
          width: on ? 1.8 : 1.3,
        ),
      ),
      child: on
          ? Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: Palette.accent,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}

/// Monthly or yearly, with the price on the right and the better value
/// called out rather than hidden in the arithmetic.
class PlanOption extends StatelessWidget {
  const PlanOption({
    super.key,
    required this.title,
    required this.sub,
    required this.price,
    required this.on,
    required this.onTap,
    this.best = false,
  });

  final String title;
  final String sub;
  final String price;
  final bool on;
  final bool best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: on,
      label: '$title $price',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.press,
          curve: Motion.pressCurve,
          padding: const EdgeInsets.fromLTRB(14, 15, 16, 15),
          decoration: BoxDecoration(
            color: on ? Palette.mintWash : Palette.field,
            borderRadius: BorderRadius.circular(Sizes.cardRadius),
            border: Border.all(
              color: on ? Palette.mint : Palette.line,
              width: on ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              PickDot(on: on),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(child: Text(title, style: Fonts.rowTitle)),
                        if (best) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            height: Sizes.badgeH,
                            padding: const EdgeInsets.symmetric(horizontal: 7),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Palette.mint,
                              borderRadius: BorderRadius.circular(
                                Sizes.badgeH / 2,
                              ),
                            ),
                            child: const Text('BEST VALUE', style: Fonts.badge),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(sub, style: Fonts.rowSub),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                price,
                style: Fonts.rowTitle.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A way to pay, chosen from a plain list rather than a tinted card — the
/// plan above it is the decision, this is only the mechanism.
class PickRow extends StatelessWidget {
  const PickRow({
    super.key,
    required this.label,
    required this.sub,
    required this.on,
    required this.onTap,
    this.icon,
  });

  final String label;
  final String sub;
  final bool on;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final IconData? glyph = icon;

    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: <Widget>[
              PickDot(on: on),
              const SizedBox(width: 14),
              if (glyph != null) ...<Widget>[
                Icon(
                  glyph,
                  size: 18,
                  color: on ? Palette.accent : Palette.inkMuted,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: Fonts.rowTitle.copyWith(
                        fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(sub, style: Fonts.rowSub),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One beat of an after-payment timeline: done, happening, or still to come.
class StepLine extends StatelessWidget {
  const StepLine({
    super.key,
    required this.at,
    required this.step,
    required this.title,
    required this.sub,
    this.last = false,
  });

  final int at;
  final int step;
  final String title;
  final String sub;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final bool done = step > at;
    final bool live = step == at;
    final Color tint = done || live ? Palette.ink : Palette.inkFaint;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Column(
          children: <Widget>[
            _Mark(done: done, live: live),
            if (!last)
              Container(
                width: 1.4,
                height: 30,
                margin: const EdgeInsets.symmetric(vertical: 3),
                color: done ? Palette.mint : Palette.line,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : Sizes.stackGap + 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Fonts.rowTitle.copyWith(
                    color: tint,
                    fontWeight: live ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  sub,
                  style: Fonts.rowSub.copyWith(
                    color: done || live ? Palette.inkMuted : Palette.inkFaint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.done, required this.live});

  final bool done;
  final bool live;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Motion.press,
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done ? Palette.accent : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: done
              ? Palette.accent
              : live
              ? Palette.dot
              : Palette.track,
          width: live ? 1.8 : 1.4,
        ),
      ),
      child: done
          ? const Icon(Icons.check_rounded, size: 14, color: Palette.onInk)
          : live
          ? Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: Palette.dot,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}
