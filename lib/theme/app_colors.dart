import 'package:flutter/material.dart';

/// The shared base palette of Autumn Pages. Every colour used in the UI comes from here,
/// so changing the look of the whole app means editing this one file.
class AppColors {
  AppColors._(); // Not meant to be instantiated.

  static const Color cream = Color(0xFFF7EFE0); // page background
  static const Color creamLight = Color(0xFFFCF8EF); // cards, inputs
  static const Color beige = Color(0xFFE9DAC0); // borders, chips
  static const Color caramel = Color(0xFFC98B3C); // highlights, ratings
  static const Color caramelDeep = Color(0xFF9A6422); // darker caramel for text on cream
  static const Color terracotta = Color(0xFFA24E2C); // primary buttons
  static const Color coffee = Color(0xFF6F4E37); // secondary text
  static const Color espresso = Color(0xFF3B2A20); // main text
  static const Color olive = Color(0xFF6B7140); // "available" / success
}
