import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/palette.dart';
import '../../theme/sizes.dart';

class Plate extends StatelessWidget {
  const Plate({super.key, required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Sizes.plateRadius),
      child: ColoredBox(
        color: Palette.plate,
        child: CustomPaint(
          painter: const _Hatch(),
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Padding(
              padding: const EdgeInsets.all(Sizes.plateInset),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(note, style: Fonts.note),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hatch extends CustomPainter {
  const _Hatch();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Palette.stripe
      ..strokeWidth = Sizes.hatchW
      ..style = PaintingStyle.stroke;

    for (
      double x = -size.height;
      x < size.width + Sizes.hatchGap;
      x += Sizes.hatchGap
    ) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Hatch old) => false;
}
