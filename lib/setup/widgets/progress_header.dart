import 'package:flutter/material.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

/// The screens of setup, in the order they are walked.
enum SetupStep { details, verify, place, invite, reach, sent }

abstract final class Steps {
  static const double start = 0;

  /// The steps that actually happen. Confirming the number is only a step
  /// when signing in has not already done it — so the bar counts five for
  /// someone who came in by phone, and six for everyone else.
  static List<SetupStep> flow({required bool verify}) => <SetupStep>[
    SetupStep.details,
    if (verify) SetupStep.verify,
    SetupStep.place,
    SetupStep.invite,
    SetupStep.reach,
    SetupStep.sent,
  ];

  /// Where the bar stands on the first screen of setup. Onboarding and
  /// signing in are already behind you by then, and the bar should say so
  /// rather than starting again from nothing.
  static const double floor = 0.4;

  /// How full the bar sits on [step]. Details always reads [floor], however
  /// you signed in; the rest share what is left, so a route with an extra
  /// step simply moves in smaller increments.
  static double at(SetupStep step, {required bool verify}) {
    final List<SetupStep> live = flow(verify: verify);
    final int i = live.indexOf(step);
    if (i <= 0) return floor;
    return floor + (1 - floor) * i / (live.length - 1);
  }

  /// Where it was on the screen before [step], so the bar animates from the
  /// number the person last saw.
  static double before(SetupStep step, {required bool verify}) {
    final List<SetupStep> live = flow(verify: verify);
    final int i = live.indexOf(step);
    return i <= 0 ? start : at(live[i - 1], verify: verify);
  }
}

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({
    super.key,
    required this.from,
    required this.to,
    this.onBack,
  });

  final double from;
  final double to;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Sizes.backH,
      child: Row(
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack ?? Navigator.of(context).pop,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.arrow_back, size: 18, color: Palette.inkSoft),
                SizedBox(width: 8),
                Text('Back', style: Fonts.back),
              ],
            ),
          ),
          const Spacer(),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: from, end: to),
            duration: Motion.bar,
            curve: Motion.barCurve,
            builder: (BuildContext context, double v, _) {
              return Row(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Sizes.barRadius),
                    child: SizedBox(
                      width: Sizes.barW,
                      height: Sizes.barH,
                      child: ColoredBox(
                        color: Palette.track,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: v.clamp(0.0, 1.0),
                          child: const ColoredBox(color: Palette.ink),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: Sizes.pctGap),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '${(v * 100).round()}%',
                      style: Fonts.step,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
