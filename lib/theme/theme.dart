import 'package:flutter/material.dart';

import 'fonts.dart';
import 'palette.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: Palette.ink,
          brightness: Brightness.light,
        ).copyWith(
          surface: Palette.canvas,
          onSurface: Palette.ink,
          primary: Palette.ink,
          onPrimary: Palette.onInk,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Palette.canvas,
      fontFamily: Fonts.family,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: const TextTheme(
        headlineLarge: Fonts.headline,
        bodyLarge: Fonts.body,
        labelLarge: Fonts.btn,
        bodySmall: Fonts.footer,
      ),
    );
  }
}
