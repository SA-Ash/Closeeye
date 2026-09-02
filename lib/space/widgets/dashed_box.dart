import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../theme/palette.dart';

class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.radius,
    required this.child,
    this.color = Palette.line,
    this.dash = 6,
    this.gap = 4.5,
    this.width = 1.3,
  });

  final double radius;
  final Widget child;
  final Color color;
  final double dash;
  final double gap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _Dashes(
        radius: radius,
        color: color,
        dash: dash,
        gap: gap,
        width: width,
      ),
      child: child,
    );
  }
}

class _Dashes extends CustomPainter {
  const _Dashes({
    required this.radius,
    required this.color,
    required this.dash,
    required this.gap,
    required this.width,
  });

  final double radius;
  final Color color;
  final double dash;
  final double gap;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;

    for (final PathMetric m in path.computeMetrics()) {
      final double step = dash + gap;
      final int count = (m.length / step).round().clamp(1, 400);
      final double fit = m.length / count;
      final double on = fit * dash / step;
      for (int i = 0; i < count; i++) {
        final double at = i * fit;
        canvas.drawPath(m.extractPath(at, at + on), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) =>
      old.radius != radius ||
      old.color != color ||
      old.dash != dash ||
      old.gap != gap ||
      old.width != width;
}
