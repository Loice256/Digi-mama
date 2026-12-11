import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'digimama_colors.dart';

abstract final class DigiMamaRadii {
  static const double mintSheet = 36;
  static const double modalSheet = 30;
  static const double insightCard = 28;
  static const double bentoCard = 26;
  static const double milestoneCard = 24;
  static const double frostedCard = 22;
  static const double innerCard = 18;
  static const double input = 14;
  static const double pill = 999;
}

abstract final class DigiMamaSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double screenHorizontal = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class DigiMamaShadows {
  static const List<BoxShadow> softCard = [
    BoxShadow(
      color: Color(0x0F0F172A),
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> frostedCard = [
    BoxShadow(
      color: Color(0x120F172A),
      blurRadius: 32,
      offset: Offset(0, 14),
    ),
  ];

  static const List<BoxShadow> charcoalButton = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> butterCard = [
    BoxShadow(
      color: Color(0x29D9B35C),
      blurRadius: 26,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> mintSheet = [
    BoxShadow(
      color: Color(0x1410B981),
      blurRadius: 28,
      offset: Offset(0, -10),
    ),
  ];
}

abstract final class DigiMamaTheme {
  static ThemeData buildTheme({bool highContrast = false}) {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: DigiMamaColors.primaryTeal,
      onPrimary: DigiMamaColors.surfaceWhite,
      secondary: DigiMamaColors.mintTop,
      onSecondary: DigiMamaColors.charcoal,
      error: DigiMamaColors.urgentTitle,
      onError: DigiMamaColors.surfaceWhite,
      surface: DigiMamaColors.surfaceWhite,
      onSurface: DigiMamaColors.textPrimary,
      surfaceContainerHighest: DigiMamaColors.canvas,
      outline: highContrast
          ? DigiMamaColors.charcoal
          : DigiMamaColors.inputBorder,
    );

    final baseTextTheme = GoogleFonts.poppinsTextTheme().apply(
      bodyColor: DigiMamaColors.textPrimary,
      displayColor: DigiMamaColors.textHeading,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: DigiMamaColors.canvas,
      textTheme: baseTextTheme,
      splashFactory: InkRipple.splashFactory,
      focusColor: DigiMamaColors.primaryTeal.withValues(alpha: 0.2),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: DigiMamaColors.textPrimary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DigiMamaColors.charcoal,
          foregroundColor: DigiMamaColors.surfaceWhite,
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
          elevation: 0,
          textStyle: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DigiMamaColors.surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DigiMamaRadii.input),
          borderSide: const BorderSide(color: DigiMamaColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DigiMamaRadii.input),
          borderSide: const BorderSide(color: DigiMamaColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DigiMamaRadii.input),
          borderSide: const BorderSide(
            color: DigiMamaColors.primaryTeal,
            width: 2,
          ),
        ),
      ),
    );
  }
}
