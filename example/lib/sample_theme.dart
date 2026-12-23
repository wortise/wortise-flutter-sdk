import 'package:flutter/material.dart';

abstract final class SampleTheme {
  static const _seed = Color(0xFFB01B4F);

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
      primary: const Color(0xFFFFB1C4),
      onPrimary: const Color(0xFF611430),
      primaryContainer: const Color(0xFF7D2946),
      onPrimaryContainer: const Color(0xFFFFD9E1),
      secondary: const Color(0xFFE4BDC4),
      onSecondary: const Color(0xFF43292F),
      secondaryContainer: const Color(0xFF5C3F45),
      onSecondaryContainer: const Color(0xFFFFD9E1),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      surface: const Color(0xFF1A1113),
      onSurface: const Color(0xFFF0DEE0),
      onSurfaceVariant: const Color(0xFFD5C2C6),
      outline: const Color(0xFF9E8C90),
      outlineVariant: const Color(0xFF514347),
    ),
  );

  static final light = _build(
    ColorScheme.fromSeed(
      seedColor: _seed,
      primary: _seed,
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFFFD9E1),
      onPrimaryContainer: const Color(0xFF3F0019),
      secondary: const Color(0xFF75565D),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFFFFD9E1),
      onSecondaryContainer: const Color(0xFF2C151B),
      error: const Color(0xFFBA1A1A),
      onError: const Color(0xFFFFFFFF),
      surface: const Color(0xFFFFF8F8),
      onSurface: const Color(0xFF22191B),
      onSurfaceVariant: const Color(0xFF514347),
      outline: const Color(0xFF837377),
      outlineVariant: const Color(0xFFD5C2C6),
    ),
  );

  static Color success(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF7FD98A)
      : const Color(0xFF2E7D32);

  static ThemeData _build(ColorScheme colors) {
    return ThemeData(
      colorScheme: colors,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
    );
  }
}
