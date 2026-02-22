import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:pinput/pinput.dart';

class OtpInput extends StatelessWidget {
  const OtpInput({super.key, this.onChanged});

  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    const length = 6;
    const borderColor = AppColors.primary;
    const errorColor = AppColors.secondary;
    const fillColor = Colors.transparent;
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 60,
      textStyle: GoogleFonts.dmSans(fontSize: 22, color: const Color.fromRGBO(30, 60, 87, 1)),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.neutral20),
      ),
    );

    return Pinput(
      length: length,
      pinAnimationType: PinAnimationType.fade,
      onChanged: onChanged,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: defaultPinTheme.copyWith(
        decoration: defaultPinTheme.decoration!.copyWith(border: Border.all(color: borderColor)),
      ),
      errorPinTheme: defaultPinTheme.copyWith(
        decoration: BoxDecoration(color: errorColor, borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
