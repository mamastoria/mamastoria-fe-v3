class TextNormalizer {
  static String _capitalizeWord(String word) {
    if (word.isEmpty) return word;
    // Preserve acronyms (ALL CAPS, length >= 2)
    final hasLetter = RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(word);
    if (hasLetter && word == word.toUpperCase() && word.length >= 2) return word;

    // Handle apostrophes/hyphens within names (e.g., O'Neil, Jean-Luc)
    String capitalizeToken(String token) {
      if (token.isEmpty) return token;
      final first = token[0].toUpperCase();
      final rest = token.length > 1 ? token.substring(1).toLowerCase() : '';
      return '$first$rest';
    }

    return word
        .split('-')
        .map((part) => part
            .split("'")
            .map(capitalizeToken)
            .join("'"))
        .join('-');
  }

  // Title Case for titles
  static String titleCase(String? input) {
    final s = input?.trim() ?? '';
    if (s.isEmpty) return s;
    return s
        .split(RegExp(r'\s+'))
        .map(_capitalizeWord)
        .join(' ');
  }

  // Name Case for person/creator names
  static String nameCase(String? input) => titleCase(input);

  // Sentence Case for synopsis/paragraphs.
  // If input is all upper or all lower, normalize; otherwise keep existing internal casing but
  // ensure first character of sentences is uppercase.
  static String sentenceCase(String? input) {
    final original = input?.trim() ?? '';
    if (original.isEmpty) return original;

    bool isAllLettersUpper(String s) {
      final letters = s.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ]'), '');
      return letters.isNotEmpty && letters == letters.toUpperCase();
    }
    bool isAllLettersLower(String s) {
      final letters = s.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ]'), '');
      return letters.isNotEmpty && letters == letters.toLowerCase();
    }

    final shouldLower = isAllLettersUpper(original) || isAllLettersLower(original);
    final base = shouldLower ? original.toLowerCase() : original;

    final buffer = StringBuffer();
    bool capitalizeNext = true;
    for (int i = 0; i < base.length; i++) {
      final ch = base[i];
      if (capitalizeNext && RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(ch)) {
        buffer.write(ch.toUpperCase());
        capitalizeNext = false;
      } else {
        buffer.write(ch);
      }

      if (RegExp(r'[.!?]').hasMatch(ch)) {
        capitalizeNext = true;
      }
    }
    return buffer.toString();
  }
}
