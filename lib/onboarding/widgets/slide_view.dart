import 'package:flutter/widgets.dart';

import '../../theme/fonts.dart';
import '../../theme/motion.dart';
import '../../theme/sizes.dart';
import '../slides.dart';
import 'plate.dart';

class SlideView extends StatelessWidget {
  const SlideView({super.key, required this.slide, required this.offset});

  final Slide slide;
  final double offset;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double d = offset.abs();
    if (d >= 1) return const SizedBox.expand();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sizes.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: Sizes.plateGap),
          Flexible(
            child: Transform.translate(
              offset: Offset(offset * width * Motion.plateLag, 0),
              child: Transform.scale(
                scale: 1 - Motion.recede * d,
                child: SizedBox(
                  height: Sizes.plateH,
                  child: Plate(note: slide.note),
                ),
              ),
            ),
          ),
          const SizedBox(height: Sizes.headlineGap),
          Transform.translate(
            offset: Offset(offset * width * Motion.copyLag, 0),
            child: Opacity(
              opacity: (1 - d * Motion.fade).clamp(0.0, 1.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    height: Sizes.headlineH,
                    child: Text(slide.headline, style: Fonts.headline),
                  ),
                  const SizedBox(height: Sizes.bodyGap),
                  SizedBox(
                    height: Sizes.bodyH,
                    child: Text(slide.body, style: Fonts.body),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
