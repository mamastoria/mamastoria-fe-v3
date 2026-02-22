import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';

class AppleButton extends StatelessWidget {
  final String text;

  const AppleButton({super.key, this.text = ''});

  bool get _isSupportAppleSignIn => !kIsWeb && Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    if (!_isSupportAppleSignIn) return Container();

    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.apple, color: Colors.black, size: 24),
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        label: Text(
          text,
          style: const TextStyle(color: AppColors.neutral, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
