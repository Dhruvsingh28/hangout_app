import 'package:flutter/material.dart';

/// Single source for every colour in the app.
class ColorResource {
  ColorResource._();

  // --- Brand ---
  static const Color brandPrimary = Color(0xFFD2451E);
  static const Color brandDark = Color(0xFFA83313);
  static const Color brandSoft = Color(0xFFFCEDE7);

  // --- Backgrounds & Surfaces ---
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color scaffoldBg = Color(0xFFFAF8F5);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // --- Text ---
  static const Color primaryText = Color(0xFF1C1917);
  static const Color secondaryText = Color(0xFF57534E);
  static const Color lightText = Color(0xFFA8A29E);
  static const Color onBrandText = Color(0xFFFFFFFF);

  // --- Feedback ---
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFE9F7EE);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFFF4DE);
  static const Color error = Color(0xFFD93025);
  static const Color info = Color(0xFF2563EB);

  // --- Utility ---
  static const Color greyBorder = Color(0xFFE7E5E4);
  static const Color greyFill = Color(0xFFF3F1EE);
  static const Color shadow = Color(0x0D000000);
}
