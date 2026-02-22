import 'package:flutter/material.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/screens/category_comics_screen.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Screen untuk kategori: Keluarga & Anak-anak
class FamilyKidsComicsScreen extends StatelessWidget {
  const FamilyKidsComicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return CategoryComicsScreen(
      categoryTitle: t.genreFamilyKids.replaceAll('\n', ' '),
      categoryIcon: PhosphorIconsRegular.houseLine,
      genreIds: [1, 5, 9, 11], // Fiksi Keluarga, Fabel, Edukasi, Superhero Keluarga
    );
  }
}
