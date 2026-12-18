import 'package:flutter/material.dart';

import '../models/season.dart';
import 'season_palette.dart';

/// Central place for the app's ThemeData and a few shared style helpers.
/// The structure is the same for every season; only the palette changes.
class AppTheme {
  AppTheme._();

  /// Serif fonts that already exist on most devices (no extra package needed).
  static const List<String> serifFallback = [
    'Georgia',
    'Times New Roman',
    'Noto Serif',
    'serif',
  ];

  /// A serif TextStyle used for titles so the app feels like a printed book.
  /// When [color] is null the text inherits the theme's text colour.
  static TextStyle serif({
    double size = 20,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: serifFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  /// Shared look for every text field (search boxes and the login form).
  static InputDecoration inputDecoration(
    BuildContext context, {
    String? label,
    String? hint,
    IconData? icon,
    Widget? suffix,
  }) {
    final p = context.palette;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, color: p.coffee),
      suffixIcon: suffix,
      filled: true,
      fillColor: p.creamLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(p.beige),
      enabledBorder: border(p.beige),
      focusedBorder: border(p.terracotta, 2),
      errorBorder: border(const Color(0xFFB3261E)),
      focusedErrorBorder: border(const Color(0xFFB3261E), 2),
    );
  }

  /// Builds the full theme for one season.
  static ThemeData forSeason(Season season, {bool dark = false}) {
    final seasonPalette = SeasonPalette.forSeason(season);
    final p = dark ? seasonPalette.dark : seasonPalette;

    final scheme = ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: p.terracotta,
      onPrimary: p.cream,
      secondary: p.olive,
      onSecondary: p.cream,
      tertiary: p.caramel,
      onTertiary: p.espresso,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: p.creamLight,
      onSurface: p.espresso,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = base.textTheme.apply(
      bodyColor: p.espresso,
      displayColor: p.espresso,
    );

    TextStyle? serifOf(TextStyle? style) => style?.copyWith(
          fontFamily: 'Georgia',
          fontFamilyFallback: serifFallback,
          fontWeight: FontWeight.w700,
        );

    return base.copyWith(
      // The palette travels with the theme: context.palette reads it back.
      extensions: <ThemeExtension<dynamic>>[p],
      scaffoldBackgroundColor: p.cream,
      textTheme: text.copyWith(
        headlineMedium: serifOf(text.headlineMedium),
        headlineSmall: serifOf(text.headlineSmall),
        titleLarge: serifOf(text.titleLarge),
        titleMedium: serifOf(text.titleMedium),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.cream,
        foregroundColor: p.espresso,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: serif(size: 20, color: p.espresso),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.terracotta,
          foregroundColor: p.cream,
          disabledBackgroundColor: p.beige,
          disabledForegroundColor: p.coffee,
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.beige,
        selectedColor: p.caramel,
        labelStyle: TextStyle(
          color: p.espresso,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.creamLight,
        indicatorColor: p.caramel.withValues(alpha: 0.35),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.espresso,
        contentTextStyle: TextStyle(color: p.cream),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
