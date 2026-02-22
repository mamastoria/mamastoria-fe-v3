import 'package:flutter/material.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/screens/category_comics_screen.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Screen untuk kategori: Komedi & Lifestyle
class ComedyLifestyleComicsScreen extends StatelessWidget {
  const ComedyLifestyleComicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return CategoryComicsScreen(
      categoryTitle: t.genreComedyLifestyle.replaceAll('\n', ' '),
      categoryIcon: PhosphorIconsRegular.smiley,
      genreIds: [3, 2, 12], // Komedi, Slice of Life, Kuliner & Lifestyle
    );
  }
}
