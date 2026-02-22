import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';

class MaterialTheme {
  const MaterialTheme();

  ThemeData get light => _theme(lightScheme());

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primary3,
      onPrimaryContainer: AppColors.primary100,

      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.secondary10,
      onSecondaryContainer: Color(0xFF33000F),

      tertiary: Color(0xFFFF9B2F), // Orange
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFFFEBD5),
      onTertiaryContainer: Color(0xFF331F09),

      error: Color(0xFFB3261E),
      onError: Colors.white,
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),

      surface: AppColors.primary3,
      onSurface: AppColors.neutral,

      surfaceContainer: AppColors.primary10,
      onSurfaceVariant: AppColors.foreground,

      outline: Color(0xFF919191),
      outlineVariant: Color(0xFFB5B5B5),

      shadow: Colors.black,
      scrim: Colors.black,

      inverseSurface: AppColors.neutral,
      onInverseSurface: AppColors.neutral10,
      inversePrimary: AppColors.primary60,

      surfaceTint: AppColors.primary,
    );
  }

  ThemeData _theme(ColorScheme cs) {
    final TextTheme bodyTextTheme = GoogleFonts.rubikTextTheme();
    final TextTheme displayTextTheme = GoogleFonts.quicksandTextTheme();

    final TextTheme textTheme = displayTextTheme
        .copyWith(
          // HEADLINE
          headlineLarge: displayTextTheme.headlineLarge?.copyWith(
            fontSize: FontSize.xl,
            fontWeight: FontWeight.bold,
          ),
          headlineSmall: displayTextTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: FontSize.lg,
          ),

          // TITLE
          titleLarge: bodyTextTheme.titleLarge?.copyWith(
            fontSize: FontSize.md,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: displayTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.onSurfaceVariant,
          ),
          titleSmall: displayTextTheme.titleSmall?.copyWith(fontSize: FontSize.sm),

          // BODY
          bodyLarge: bodyTextTheme.bodyLarge,
          bodyMedium: bodyTextTheme.bodyMedium?.copyWith(fontSize: FontSize.sm),
          bodySmall: bodyTextTheme.bodySmall?.copyWith(fontSize: FontSize.xs),

          // LABEL
          labelLarge: bodyTextTheme.labelLarge?.copyWith(
            fontSize: FontSize.base,
            fontWeight: FontWeight.w600,
          ),
          labelMedium: bodyTextTheme.labelMedium?.copyWith(
            fontSize: FontSize.sm,
            fontWeight: FontWeight.w600,
          ),
          labelSmall: displayTextTheme.labelSmall?.copyWith(
            fontSize: FontSize.xs,
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(bodyColor: cs.onSurface, displayColor: cs.onSurfaceVariant);

    return ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      colorScheme: cs,
      textTheme: textTheme,
      scaffoldBackgroundColor: cs.surface,
      canvasColor: cs.surface,
      appBarTheme: AppBarTheme(
        foregroundColor: cs.onSurfaceVariant,
        surfaceTintColor: Colors.transparent,
      ),

      dividerTheme: const DividerThemeData(color: AppColors.neutral30),
      fontFamily: GoogleFonts.quicksand().fontFamily,

      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary70,
        labelStyle: textTheme.titleMedium,
      ),

      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintStyle: const TextStyle(color: AppColors.neutral40, fontSize: FontSize.sm),
        suffixIconColor: cs.inverseSurface,

        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),

      dialogTheme: DialogThemeData(
        titleTextStyle: textTheme.titleLarge,
        actionsPadding: const EdgeInsets.only(
          right: AppSpacing.padding,
          bottom: AppSpacing.padding / 2,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: Colors.blue,
        contentTextStyle: textTheme.bodyLarge?.copyWith(color: cs.surface),
      ),
    );
  }
}
