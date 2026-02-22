import 'package:flutter/material.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/screens/category_comics_screen.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Screen untuk kategori: Petualangan & Fantasi
class AdventureFantasyComicsScreen extends StatelessWidget {
  const AdventureFantasyComicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return CategoryComicsScreen(
      categoryTitle: t.genreAdventureFantasy.replaceAll('\n', ' '),
      categoryIcon: PhosphorIconsRegular.compass,
      genreIds: [4, 6, 7, 10], // Petualangan, Fantasi, Misteri Ringan, Sejarah/Legenda
    );
  }
}
