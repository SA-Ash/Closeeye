import 'package:flutter/widgets.dart';

import '../../theme/palette.dart';
import '../../theme/sizes.dart';

class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.progress, required this.steps});

  final double progress;
  final int steps;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < steps; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: Sizes.stepGap),
          SizedBox(
            width: Sizes.stepW,
            height: Sizes.stepH,
            child: CustomPaint(
              painter: _Step(fill: (progress - i + 1).clamp(0.0, 1.0)),
            ),
          ),
        ],
      ],
    );
  }
}

class _Step extends CustomPainter {
  const _Step({required this.fill});

  final double fill;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect track = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(Sizes.stepRadius),
    );
    canvas.drawRRect(track, Paint()..color = Palette.track);
    if (fill <= 0) return;
    canvas
      ..save()
      ..clipRRect(track)
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width * fill, size.height),
        Paint()..color = Palette.ink,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Step old) => old.fill != fill;
}
