import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/palette.dart';
import '../../theme/sizes.dart';

abstract final class Marks {
  static const String google = 'assets/Icons/google-icon.svg';
  static const String apple = 'assets/Icons/apple-icon.svg';
}

class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key, this.size = Sizes.glyph});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(Marks.google, width: size, height: size);
  }
}

class AppleMark extends StatelessWidget {
  const AppleMark({
    super.key,
    this.size = Sizes.glyph,
    this.color = Palette.onInk,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      Marks.apple,
      width: size + 2,
      height: size + 2,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

class LogoMark extends StatelessWidget {
  const LogoMark({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Sizes.markAura,
      height: Sizes.markAura,
      child: Center(
        child: Container(
          width: Sizes.markAura,
          height: Sizes.markAura,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Palette.aura,
            shape: BoxShape.circle,
          ),
          child: Container(
            width: Sizes.markD,
            height: Sizes.markD,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Palette.disc,
              shape: BoxShape.circle,
            ),
            child: Container(
              width: Sizes.markDot,
              height: Sizes.markDot,
              decoration: const BoxDecoration(
                color: Palette.orb,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
