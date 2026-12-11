import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'digimama_colors.dart';

/// Poppins typography scale throughout DigiMama.
/// Clean, modern, scannable proportions with safe system fallback offline.
abstract final class DigiMamaTypography {
  static TextStyle _base({
    required double fontSize,
    required FontWeight fontWeight,
    double? height,
    double? letterSpacing,
    Color color = DigiMamaColors.textPrimary,
    List<FontFeature>? fontFeatures,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: fontFeatures,
    );
  }

  static TextStyle heroTitle({Color color = DigiMamaColors.textHeading}) => _base(
        fontSize: 30,
        fontWeight: FontWeight.w600,
        height: 1.15,
        letterSpacing: -0.6,
        color: color,
      );

  static TextStyle pageTitle({Color color = DigiMamaColors.textHeading}) => _base(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.16,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle sectionTitle({Color color = DigiMamaColors.textHeading}) => _base(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.22,
        letterSpacing: -0.3,
        color: color,
      );

  static TextStyle cardTitle({Color color = DigiMamaColors.textPrimary}) => _base(
        fontSize: 17.5,
        fontWeight: FontWeight.w600,
        height: 1.26,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle subtitle({Color color = DigiMamaColors.textPrimary}) => _base(
        fontSize: 15.5,
        fontWeight: FontWeight.w500,
        height: 1.28,
        color: color,
      );

  static TextStyle bentoTitle({Color color = DigiMamaColors.textPrimary}) => _base(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: 1.24,
        color: color,
      );

  static TextStyle bodyMedium({Color color = DigiMamaColors.textPrimary}) => _base(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: color,
      );

  static TextStyle body({Color color = DigiMamaColors.textBody}) => _base(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: color,
      );

  static TextStyle caption({Color color = DigiMamaColors.textSecondary}) => _base(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: color,
      );

  static TextStyle overline({Color color = DigiMamaColors.primaryTeal}) => _base(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 1.0,
        color: color,
      );

  static TextStyle statNumber({Color color = DigiMamaColors.textHeading}) => _base(
        fontSize: 25,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: -0.5,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
