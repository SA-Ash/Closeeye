import 'package:flutter/material.dart';

import '../theme/motion.dart';

class FadeRoute<T> extends PageRouteBuilder<T> {
  FadeRoute({required Widget child})
    : super(
        transitionDuration: Motion.handoff,
        reverseTransitionDuration: Motion.handoff,
        pageBuilder: (_, _, _) => child,
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> anim,
              Animation<double> _,
              Widget child,
            ) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: anim,
                  curve: const Interval(0.35, 1, curve: Curves.easeOut),
                ),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.97, end: 1).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                  ),
                  child: child,
                ),
              );
            },
      );
}
