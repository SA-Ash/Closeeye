import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';

class SkipButton extends StatelessWidget {
  const SkipButton({super.key, required this.opacity, required this.onTap});

  final double opacity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool active = opacity > 0.05;

    return IgnorePointer(
      ignoring: !active,
      child: Opacity(
        opacity: opacity,
        child: Semantics(
          button: true,
          excludeSemantics: !active,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Text('Skip', style: Fonts.skip),
            ),
          ),
        ),
      ),
    );
  }
}
