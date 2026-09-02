import 'package:flutter/material.dart';

import 'palette.dart';

abstract final class Fonts {
  static const String family = 'Figtree';
  static const String mono = 'PlexMono';

  static const TextStyle headline = TextStyle(
    fontFamily: family,
    fontSize: 30,
    height: 1.32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: Palette.ink,
  );

  static const TextStyle title = TextStyle(
    fontFamily: family,
    fontSize: 26,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: Palette.ink,
  );

  static const TextStyle lead = TextStyle(
    fontFamily: family,
    fontSize: 15.5,
    height: 1.45,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    color: Palette.inkMuted,
  );

  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontSize: 18,
    height: 1.6,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    color: Palette.inkSoft,
  );

  static const TextStyle btn = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: Palette.onInk,
  );

  static const TextStyle skip = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 1.0,
    fontWeight: FontWeight.w500,
    color: Palette.inkMuted,
  );

  static const TextStyle footer = TextStyle(
    fontFamily: family,
    fontSize: 12.5,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: Palette.inkFaint,
  );

  static const TextStyle note = TextStyle(
    fontFamily: mono,
    fontSize: 11,
    height: 1.45,
    color: Palette.inkFaint,
  );

  static const TextStyle brand = TextStyle(
    fontFamily: family,
    fontSize: 29,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.7,
    color: Palette.ink,
  );

  static const TextStyle tag = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    color: Palette.inkMuted,
  );

  static const TextStyle provider = TextStyle(
    fontFamily: family,
    fontSize: 16.5,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: Palette.ink,
  );

  static const TextStyle providerOn = TextStyle(
    fontFamily: family,
    fontSize: 16.5,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: Palette.onInk,
  );

  static const TextStyle label = TextStyle(
    fontFamily: mono,
    fontSize: 11,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: Palette.inkFaint,
  );

  static const TextStyle input = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
    color: Palette.ink,
  );

  static const TextStyle rule = TextStyle(
    fontFamily: mono,
    fontSize: 11.5,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.1,
    color: Palette.inkFaint,
  );

  static const TextStyle dim = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: Palette.inkFaint,
  );

  static const TextStyle step = TextStyle(
    fontFamily: mono,
    fontSize: 11,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.3,
    color: Palette.inkFaint,
  );

  static const TextStyle hint = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: Palette.inkMuted,
  );

  static const TextStyle code = TextStyle(
    fontFamily: mono,
    fontSize: 24,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: Palette.ink,
  );

  static const TextStyle aside = TextStyle(
    fontFamily: family,
    fontSize: 14.5,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: Palette.inkMuted,
  );

  static const TextStyle link = TextStyle(
    fontFamily: family,
    fontSize: 14.5,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: Palette.ink,
  );

  static const TextStyle linkOff = TextStyle(
    fontFamily: family,
    fontSize: 14.5,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: Palette.inkFaint,
  );

  static const TextStyle stamp = TextStyle(
    fontFamily: mono,
    fontSize: 11,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.3,
    color: Palette.inkFaint,
  );

  static const TextStyle hello = TextStyle(
    fontFamily: family,
    fontSize: 27,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: Palette.ink,
  );

  static const TextStyle face = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 1.1,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: Palette.ink,
  );

  static const TextStyle faceSub = TextStyle(
    fontFamily: family,
    fontSize: 11.5,
    height: 1.1,
    fontWeight: FontWeight.w400,
    color: Palette.inkFaint,
  );

  static const TextStyle panelTitle = TextStyle(
    fontFamily: family,
    fontSize: 19,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: Palette.onDark,
  );

  static const TextStyle panelSub = TextStyle(
    fontFamily: family,
    fontSize: 13.5,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: Palette.onDarkSoft,
  );

  static const TextStyle panelBody = TextStyle(
    fontFamily: family,
    fontSize: 15.5,
    height: 1.5,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    color: Palette.onDark,
  );

  static const TextStyle panelBtn = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.0,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: Palette.disc,
  );

  static const TextStyle panelFoot = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 1.2,
    fontWeight: FontWeight.w400,
    color: Palette.onDarkSoft,
  );

  static const TextStyle comingTitle = TextStyle(
    fontFamily: family,
    fontSize: 16.5,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: Palette.ink,
  );

  static const TextStyle nav = TextStyle(
    fontFamily: family,
    fontSize: 11,
    height: 1.0,
    fontWeight: FontWeight.w500,
    color: Palette.inkMuted,
  );

  static const TextStyle navOn = TextStyle(
    fontFamily: family,
    fontSize: 11,
    height: 1.0,
    fontWeight: FontWeight.w700,
    color: Palette.accent,
  );

  static const TextStyle ask = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w400,
    color: Palette.inkFaint,
  );

  static const TextStyle rowTitle = TextStyle(
    fontFamily: family,
    fontSize: 16.5,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: Palette.ink,
  );

  static const TextStyle rowSub = TextStyle(
    fontFamily: family,
    fontSize: 13.5,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: Palette.inkMuted,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: mono,
    fontSize: 9.5,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
    color: Palette.disc,
  );

  static const TextStyle sheetTitle = TextStyle(
    fontFamily: family,
    fontSize: 22,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: Palette.ink,
  );

  static const TextStyle option = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
    color: Palette.ink,
  );

  static const TextStyle helper = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: Palette.inkMuted,
  );

  static const TextStyle waveTime = TextStyle(
    fontFamily: mono,
    fontSize: 12.5,
    height: 1.0,
    fontWeight: FontWeight.w500,
    color: Palette.inkMuted,
  );

  static const TextStyle dial = TextStyle(
    fontFamily: mono,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w500,
    color: Palette.ink,
  );

  static const TextStyle timer = TextStyle(
    fontFamily: mono,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: Palette.inkMuted,
  );

  static const TextStyle count = TextStyle(
    fontFamily: mono,
    fontSize: 11.5,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: Palette.inkFaint,
  );

  static const TextStyle chip = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 1.0,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
    color: Palette.ink,
  );

  static const TextStyle chipOn = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: Palette.dot,
  );

  static const TextStyle initial = TextStyle(
    fontFamily: family,
    fontSize: 38,
    height: 1.0,
    fontWeight: FontWeight.w600,
    color: Palette.gold,
  );

  static const TextStyle person = TextStyle(
    fontFamily: family,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: Palette.ink,
  );

  static const TextStyle pill = TextStyle(
    fontFamily: mono,
    fontSize: 12.5,
    height: 1.0,
    fontWeight: FontWeight.w500,
    color: Palette.gold,
  );

  static const TextStyle eyebrow = TextStyle(
    fontFamily: mono,
    fontSize: 10.5,
    height: 1.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: Palette.gold,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: family,
    fontSize: 16.5,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: Palette.ink,
  );

  static const TextStyle card = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: Palette.ink,
  );

  static const TextStyle row = TextStyle(
    fontFamily: family,
    fontSize: 16.5,
    height: 1.2,
    fontWeight: FontWeight.w400,
    color: Palette.ink,
  );

  static const TextStyle rowOn = TextStyle(
    fontFamily: family,
    fontSize: 16.5,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: Palette.dot,
  );

  static const TextStyle dialOn = TextStyle(
    fontFamily: mono,
    fontSize: 16.5,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: Palette.ink,
  );

  static const TextStyle dialOff = TextStyle(
    fontFamily: mono,
    fontSize: 16.5,
    height: 1.2,
    fontWeight: FontWeight.w400,
    color: Palette.inkFaint,
  );

  static const TextStyle back = TextStyle(
    fontFamily: family,
    fontSize: 15.5,
    height: 1.0,
    fontWeight: FontWeight.w500,
    color: Palette.inkSoft,
  );
}
