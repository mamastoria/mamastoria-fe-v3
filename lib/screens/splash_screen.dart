import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/utils/assets.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: SvgPicture.asset(AssetUtil.getIconPath("SplashTop"), fit: BoxFit.fitWidth),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.family / 2,
              children: [
                Image.asset(
                  "assets/images/mamastoria-large.png",
                  width: 166 * 1.2,
                  fit: BoxFit.cover,
                ),

                Text(
                  "Marketplace Komik Digital\nBerbasis AI",
                  textAlign: TextAlign.center,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, height: 0),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: SvgPicture.asset(AssetUtil.getIconPath("SplashBot"), fit: BoxFit.fitWidth),
          ),
        ],
      ),
    );
  }
}
