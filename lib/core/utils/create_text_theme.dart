import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

TextTheme createTextTheme(String bodyFontString, String displayFontString) {
  final TextTheme bodyTextTheme = GoogleFonts.getTextTheme(bodyFontString);

  final TextTheme displayTextTheme = GoogleFonts.getTextTheme(displayFontString);

  final TextTheme textTheme = displayTextTheme.copyWith(
    headlineSmall: bodyTextTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    titleLarge: bodyTextTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.bold),
    titleMedium: displayTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    bodyLarge: bodyTextTheme.bodyLarge?.copyWith(letterSpacing: 0),
    bodyMedium: bodyTextTheme.bodyMedium,
    bodySmall: bodyTextTheme.bodySmall,
    labelLarge: bodyTextTheme.labelLarge,
    labelMedium: bodyTextTheme.labelMedium?.copyWith(fontSize: 13),
    labelSmall: bodyTextTheme.labelSmall?.copyWith(fontSize: 10),
  );

  return textTheme;
}

// textTheme: GoogleFonts.quicksandTextTheme().copyWith(
//   bodyMedium: TextStyle(color: AppColors.neutral),
//   titleMedium: TextStyle(
//     color: AppColors.foreground,
//     fontWeight: FontWeight.bold,
//   ),
//   titleLarge: TextStyle(
//     color: AppColors.foreground,
//     fontWeight: FontWeight.bold,
//   ),
//   headlineLarge: TextStyle(
//     color: AppColors.foreground,
//     fontWeight: FontWeight.bold,
//   ),
//   headlineSmall: TextStyle(
//     color: AppColors.foreground,
//     fontWeight: FontWeight.bold,
//   ),
//   labelLarge: GoogleFonts.rubik(
//     color: AppColors.neutral,
//     fontWeight: FontWeight.w500,
//     letterSpacing: 0,
//   ),
// ),
//
