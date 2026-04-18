import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextStyle _inter({
    required double size,
    required double height,
    required FontWeight weight,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      color: color,
    );
  }

  static TextStyle get displayXl => _inter(size: 32, height: 40, weight: FontWeight.w600);
  static TextStyle get headingLg => _inter(size: 24, height: 32, weight: FontWeight.w600);
  static TextStyle get headingMd => _inter(size: 20, height: 28, weight: FontWeight.w600);
  static TextStyle get titleMd => _inter(size: 16, height: 24, weight: FontWeight.w600);
  static TextStyle get bodyMd => _inter(size: 16, height: 24, weight: FontWeight.w400);
  static TextStyle get bodySm => _inter(size: 14, height: 20, weight: FontWeight.w400);
  static TextStyle get labelMd => _inter(size: 14, height: 20, weight: FontWeight.w500);
  static TextStyle get caption => _inter(size: 12, height: 16, weight: FontWeight.w500);
}
