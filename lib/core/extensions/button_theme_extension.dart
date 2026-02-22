import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';

class FilledButtonStyles {
  final ColorScheme _cs;

  const FilledButtonStyles._(this._cs);
  factory FilledButtonStyles.fromColorScheme(ColorScheme cs) => FilledButtonStyles._(cs);

  ButtonStyle get primary =>
      FilledButton.styleFrom(foregroundColor: _cs.surface, backgroundColor: AppColors.primary70);
  ButtonStyle get secondary =>
      FilledButton.styleFrom(foregroundColor: _cs.surface, backgroundColor: _cs.secondary);
  ButtonStyle get quartenary => FilledButton.styleFrom(
    foregroundColor: _cs.surface,
    backgroundColor: AppColors.quarternary,
    disabledBackgroundColor: AppColors.quarternary30,
  );

  ButtonStyle get light => FilledButton.styleFrom(
    backgroundColor: _cs.surface.withValues(alpha: 0.2),
    foregroundColor: _cs.surface,
  );

  ButtonStyle get lightDim => FilledButton.styleFrom(
    backgroundColor: const Color(0xFFD5DADE).withValues(alpha: 0.2),
    overlayColor: const Color(0xFFD5DADE),
  );

  ButtonStyle get neutral =>
      FilledButton.styleFrom(backgroundColor: AppColors.neutral30, foregroundColor: _cs.surface);
}

class TextButtonStyles {
  final ColorScheme _cs;

  const TextButtonStyles._(this._cs);

  factory TextButtonStyles.fromColorScheme(ColorScheme cs) {
    return TextButtonStyles._(cs);
  }

  ButtonStyle get secondary => TextButton.styleFrom(foregroundColor: _cs.secondary);

  ButtonStyle get neutral => TextButton.styleFrom(foregroundColor: _cs.onSurface);
}

class OutlinedButtonStyles {
  final ColorScheme _cs;

  const OutlinedButtonStyles._(this._cs);

  factory OutlinedButtonStyles.fromColorScheme(ColorScheme cs) {
    return OutlinedButtonStyles._(cs);
  }

  ButtonStyle get secondary => OutlinedButton.styleFrom(
    foregroundColor: _cs.secondary,
    side: BorderSide(color: _cs.secondary),
    overlayColor: _cs.secondaryContainer.withValues(alpha: 0.1),
  );

  ButtonStyle get neutral => OutlinedButton.styleFrom(
    foregroundColor: _cs.onSurface,
    side: BorderSide(color: _cs.onSurface),
    overlayColor: _cs.onSurface.withValues(alpha: 0.1),
  );
}

extension AppButtonStyles on ThemeData {
  FilledButtonStyles get filledButtonStyles => FilledButtonStyles.fromColorScheme(colorScheme);
  TextButtonStyles get textButtonStyles => TextButtonStyles.fromColorScheme(colorScheme);
  OutlinedButtonStyles get outlinedButtonStyles =>
      OutlinedButtonStyles.fromColorScheme(colorScheme);
}
