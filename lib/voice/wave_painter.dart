import 'package:flutter/widgets.dart';

import '../theme/palette.dart';

class WaveMetrics {
  const WaveMetrics({this.bar = 3, this.gap = 3, this.radius = 1.5});

  final double bar;
  final double gap;
  final double radius;

  double get step => bar + gap;

  int fit(double width) => width <= 0 ? 0 : (width / step).floor();
}

class WavePainter extends CustomPainter {
  WavePainter({
    required this.levels,
    required this.metrics,
    required this.tone,
    required this.rest,
    required Listenable repaint,
    this.played = 1,
    this.cursor = false,
  }) : super(repaint: repaint);

  final List<double> levels;
  final WaveMetrics metrics;
  final Color tone;
  final Color rest;
  final double played;
  final bool cursor;

  @override
  void paint(Canvas canvas, Size size) {
    final int slots = metrics.fit(size.width);
    if (slots <= 0) return;

    final int count = levels.length < slots ? levels.length : slots;
    final int skip = levels.length - count;
    final double mid = size.height / 2;
    final double cap = size.height / 2 - 1;
    final double edge = size.width * played.clamp(0.0, 1.0);

    final Paint on = Paint()..color = tone;
    final Paint off = Paint()..color = rest;
    final Radius r = Radius.circular(metrics.radius);

    for (int i = 0; i < count; i++) {
      final double v = levels[skip + i].clamp(0.0, 1.0);
      final double half = (v * cap).clamp(1.0, cap);
      final double x = i * metrics.step;
      canvas.drawRRect(
        RRect.fromLTRBR(x, mid - half, x + metrics.bar, mid + half, r),
        x <= edge ? on : off,
      );
    }

    if (!cursor) return;
    canvas
      ..drawRect(
        Rect.fromLTWH(edge - 0.8, 2, 1.6, size.height - 4),
        Paint()..color = tone,
      )
      ..drawCircle(Offset(edge, 2), 3.5, Paint()..color = tone);
  }

  @override
  bool shouldRepaint(WavePainter old) =>
      old.tone != tone ||
      old.rest != rest ||
      old.cursor != cursor ||
      old.metrics != metrics ||
      !identical(old.levels, levels);
}

class WaveView extends StatelessWidget {
  const WaveView({
    super.key,
    required this.levels,
    required this.beat,
    required this.height,
    this.tone = Palette.accent,
    this.rest = Palette.wave,
    this.played = 1,
    this.cursor = false,
    this.metrics = const WaveMetrics(),
  });

  final List<double> levels;
  final Listenable beat;
  final double height;
  final Color tone;
  final Color rest;
  final double played;
  final bool cursor;
  final WaveMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: WavePainter(
            levels: levels,
            metrics: metrics,
            tone: tone,
            rest: rest,
            played: played,
            cursor: cursor,
            repaint: beat,
          ),
        ),
      ),
    );
  }
}
