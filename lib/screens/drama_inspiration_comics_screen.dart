import 'package:flutter/material.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/screens/category_comics_screen.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Screen untuk kategori: Drama & Inspirasi
class DramaInspirationComicsScreen extends StatelessWidget {
  const DramaInspirationComicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return CategoryComicsScreen(
      categoryTitle: t.genreDramaInspiration.replaceAll('\n', ' '),
      categoryIcon: PhosphorIconsRegular.heart,
      genreIds: [8], // Drama Inspiratif
    );
  }
}
