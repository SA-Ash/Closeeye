import 'package:flutter/animation.dart';

abstract final class Motion {
  static const Duration page = Duration(milliseconds: 520);
  static const Curve pageCurve = Curves.easeInOutCubic;

  static const Duration press = Duration(milliseconds: 130);
  static const Curve pressCurve = Curves.easeOut;

  static const Duration handoff = Duration(milliseconds: 460);
  static const Duration bar = Duration(milliseconds: 720);
  static const Curve barCurve = Curves.easeOutCubic;

  static const double plateLag = 0.10;
  static const double copyLag = 0.30;
  static const double recede = 0.04;
  static const double fade = 2.2;
  static const double pressScale = 0.975;
}
