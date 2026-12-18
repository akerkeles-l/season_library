import 'package:flutter/material.dart';

import '../models/season.dart';
import 'app_colors.dart';

/// One colour set per season, stored inside the app's ThemeData.
///
/// The field names are the ones from the original Autumn design (cream,
/// terracotta, caramel, ...). They describe a ROLE, not a literal colour:
///   cream       page background        creamLight  cards and inputs
///   beige       borders and chips      caramel     highlights, stars
///   caramelDeep darker highlight       terracotta  main accent, buttons
///   coffee      secondary text         espresso    main text
///   olive       "available" / success
/// The autumn palette uses exactly the original AppColors values, so the
/// the shared base colours of Autumn Pages.
@immutable
class SeasonPalette extends ThemeExtension<SeasonPalette> {
  const SeasonPalette({
    required this.cream,
    required this.creamLight,
    required this.beige,
    required this.caramel,
    required this.caramelDeep,
    required this.terracotta,
    required this.coffee,
    required this.espresso,
    required this.olive,
  });

  final Color cream;
  final Color creamLight;
  final Color beige;
  final Color caramel;
  final Color caramelDeep;
  final Color terracotta;
  final Color coffee;
  final Color espresso;
  final Color olive;

  // One shared identity: the page background (cream, creamLight), the text
  // colours (coffee, espresso) and the layout are the SAME for every season.
  // Only the accent colours change: beige (borders, chips), caramel and
  // caramelDeep (highlights), terracotta (main buttons) and olive.
  // The accent hex values come from the four palettes of the project brief.

  /// Cream, muted caramel, warm brown, muted burgundy.
  static const SeasonPalette autumn = SeasonPalette(
    cream: AppColors.cream,
    creamLight: AppColors.creamLight,
    beige: Color(0xFFEAE1D5),
    caramel: Color(0xFFB18B6B),
    caramelDeep: Color(0xFF785344),
    terracotta: Color(0xFF74454B),
    coffee: AppColors.coffee,
    espresso: AppColors.espresso,
    olive: AppColors.olive,
  );

  /// Soft ivory, misty blue-grey, muted blue, slate.
  static const SeasonPalette winter = SeasonPalette(
    cream: AppColors.cream,
    creamLight: AppColors.creamLight,
    beige: Color(0xFFC5D0D4),
    caramel: Color(0xFF8799A2),
    caramelDeep: Color(0xFF65747D),
    terracotta: Color(0xFF65747D),
    coffee: AppColors.coffee,
    espresso: AppColors.espresso,
    olive: AppColors.olive,
  );

  /// Warm ivory, dusty pink, sage green, muted rose.
  static const SeasonPalette spring = SeasonPalette(
    cream: AppColors.cream,
    creamLight: AppColors.creamLight,
    beige: Color(0xFFD9C5C3),
    caramel: Color(0xFFC49B9B),
    caramelDeep: Color(0xFF6F8068),
    terracotta: Color(0xFF6F8068),
    coffee: AppColors.coffee,
    espresso: AppColors.espresso,
    olive: AppColors.olive,
  );

  /// Warm cream, sand, muted olive, soft terracotta.
  static const SeasonPalette summer = SeasonPalette(
    cream: AppColors.cream,
    creamLight: AppColors.creamLight,
    beige: Color(0xFFD8C59E),
    caramel: Color(0xFFA8A17D),
    caramelDeep: Color(0xFF8A5A40),
    terracotta: Color(0xFFA9714F),
    coffee: AppColors.coffee,
    espresso: AppColors.espresso,
    olive: AppColors.olive,
  );

  /// Dark version of a palette (Lab 11, Dark Mode switch). Backgrounds become
  /// dark brown, text becomes light, accent colours are made lighter.
  SeasonPalette get dark {
    Color lighter(Color color) {
      final hsl = HSLColor.fromColor(color);
      return hsl.withLightness(hsl.lightness < 0.62 ? 0.62 : hsl.lightness).toColor();
    }

    return SeasonPalette(
      cream: const Color(0xFF1E1812),
      creamLight: const Color(0xFF2A2119),
      beige: const Color(0xFF4B3D30),
      caramel: lighter(caramel),
      caramelDeep: lighter(caramelDeep),
      terracotta: lighter(terracotta),
      coffee: const Color(0xFFCDB8A0),
      espresso: const Color(0xFFF5EBDD),
      olive: lighter(olive),
    );
  }

  static SeasonPalette forSeason(Season season) => switch (season) {
        Season.autumn => autumn,
        Season.winter => winter,
        Season.spring => spring,
        Season.summer => summer,
      };

  // ThemeExtension needs these two methods. `lerp` lets Flutter fade smoothly
  // from one palette to another when the season changes.
  @override
  SeasonPalette copyWith({
    Color? cream,
    Color? creamLight,
    Color? beige,
    Color? caramel,
    Color? caramelDeep,
    Color? terracotta,
    Color? coffee,
    Color? espresso,
    Color? olive,
  }) {
    return SeasonPalette(
      cream: cream ?? this.cream,
      creamLight: creamLight ?? this.creamLight,
      beige: beige ?? this.beige,
      caramel: caramel ?? this.caramel,
      caramelDeep: caramelDeep ?? this.caramelDeep,
      terracotta: terracotta ?? this.terracotta,
      coffee: coffee ?? this.coffee,
      espresso: espresso ?? this.espresso,
      olive: olive ?? this.olive,
    );
  }

  @override
  SeasonPalette lerp(ThemeExtension<SeasonPalette>? other, double t) {
    if (other is! SeasonPalette) return this;
    return SeasonPalette(
      cream: Color.lerp(cream, other.cream, t)!,
      creamLight: Color.lerp(creamLight, other.creamLight, t)!,
      beige: Color.lerp(beige, other.beige, t)!,
      caramel: Color.lerp(caramel, other.caramel, t)!,
      caramelDeep: Color.lerp(caramelDeep, other.caramelDeep, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      coffee: Color.lerp(coffee, other.coffee, t)!,
      espresso: Color.lerp(espresso, other.espresso, t)!,
      olive: Color.lerp(olive, other.olive, t)!,
    );
  }
}

/// Shortcut so widgets can write `context.palette.terracotta`.
extension SeasonPaletteContext on BuildContext {
  SeasonPalette get palette =>
      Theme.of(this).extension<SeasonPalette>() ?? SeasonPalette.autumn;
}
