import 'package:mama_story_flutter/l10n/app_localizations.dart';

/// Helper class to localize genre names
class GenreLocalizer {
  /// Map Indonesian genre names to localized strings
  static String localizeGenre(String genreName, AppLocalizations t) {
    // Normalize the input
    final normalized = genreName.toLowerCase().trim();

    // Map Indonesian genre names to localization keys
    switch (normalized) {
      case 'keluarga & anak':
      case 'keluarga dan anak':
      case 'keluarga':
      case 'family':
        return t.genreFamilyKids;

      case 'petualangan & fantasi':
      case 'petualangan dan fantasi':
      case 'petualangan':
      case 'adventure':
        return t.genreAdventureFantasy;

      case 'komedi & gaya hidup':
      case 'komedi dan gaya hidup':
      case 'komedi':
      case 'comedy':
        return t.genreComedyLifestyle;

      case 'drama & inspirasi':
      case 'drama dan inspirasi':
      case 'drama':
        return t.genreDramaInspiration;

      case 'family fiction':
      case 'fiksi keluarga':
        return t.genreFamilyFiction;

      case 'slice of life':
      case 'kehidupan sehari-hari':
        return t.genreSliceOfLife;

      case 'fantasi':
      case 'fantasy':
        return t.genreFantasy;

      case 'fabel':
      case 'fable':
        return t.genreFable;

      case 'misteri':
      case 'mystery':
        return t.genreMystery;

      case 'edukasi':
      case 'pendidikan':
      case 'education':
        return t.genreEducation;

      default:
        // Return original if no mapping found
        return genreName;
    }
  }

  /// Localize a list of genre names
  static List<String> localizeGenres(List<String> genres, AppLocalizations t) {
    return genres.map((genre) => localizeGenre(genre, t)).toList();
  }
}
