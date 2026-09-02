import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class FadeText extends StatelessWidget {
  const FadeText({
    super.key,
    required this.values,
    required this.page,
    required this.style,
    this.align = TextAlign.center,
  });

  final List<String> values;
  final double page;
  final TextStyle style;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final Map<String, double> weights = <String, double>{};
    for (int i = 0; i < values.length; i++) {
      final double w = (1 - (page - i).abs()).clamp(0.0, 1.0);
      if (w <= 0) continue;
      weights[values[i]] = (weights[values[i]] ?? 0) + w;
    }

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        for (final MapEntry<String, double> e in weights.entries)
          Opacity(
            opacity: math.sqrt(e.value.clamp(0.0, 1.0)),
            child: Text(e.key, style: style, textAlign: align),
          ),
      ],
    );
  }
}
