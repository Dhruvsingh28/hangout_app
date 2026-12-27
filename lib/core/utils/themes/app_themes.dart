import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'color_resource.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    // Seeded so Material pickers and dialogs get tones that sit with the brand
    // colour; the roles the app paints itself are pinned to ColorResource.
    final scheme =
        ColorScheme.fromSeed(
          seedColor: ColorResource.brandPrimary,
          brightness: Brightness.light,
        ).copyWith(
          primary: ColorResource.brandPrimary,
          onPrimary: ColorResource.onBrandText,
          surface: ColorResource.white,
          onSurface: ColorResource.primaryText,
          error: ColorResource.error,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ColorResource.scaffoldBg,
      // CustomText sets the font for everything the app draws itself; this
      // covers Material's own widgets, such as the time picker.
      fontFamily: GoogleFonts.manrope().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: ColorResource.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: ColorResource.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ColorResource.brandPrimary,
        foregroundColor: ColorResource.onBrandText,
        elevation: 2,
        highlightElevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColorResource.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ColorResource.greyBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ColorResource.greyBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: ColorResource.brandPrimary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
