import 'dart:math';

class TipsAndTrickItem {
  final String line1;
  final String line2;

  const TipsAndTrickItem({required this.line1, required this.line2});
}

class TipsAndTrickLibrary {
  TipsAndTrickLibrary._();

  static final Random _random = Random();

  // Indonesian tips
  static const List<TipsAndTrickItem> itemsID = [
    TipsAndTrickItem(
      line1: 'Buka cerita dengan kejadian yang langsung memicu rasa penasaran.',
      line2: 'Buat pembaca ingin tahu apa yang terjadi di halaman berikutnya.',
    ),
    TipsAndTrickItem(
      line1: 'Pilih satu konflik utama agar alur tetap fokus.',
      line2: 'Konflik yang jelas membuat cerita terasa lebih kuat.',
    ),
    TipsAndTrickItem(
      line1: 'Gunakan dialog singkat, jelas, dan sesuai karakter.',
      line2: 'Hindari paragraf panjang agar ritme baca tetap cepat.',
    ),
    TipsAndTrickItem(
      line1: 'Berikan tujuan yang jelas untuk tokoh utama.',
      line2: 'Tujuan yang kuat membuat pembaca ikut peduli.',
    ),
    TipsAndTrickItem(
      line1: 'Selipkan momen kejutan kecil di tengah cerita.',
      line2: 'Twist ringan bisa menaikkan emosi pembaca.',
    ),
    TipsAndTrickItem(
      line1: 'Pastikan setiap panel punya fungsi dalam alur.',
      line2: 'Hindari panel yang indah tapi tidak mendorong cerita.',
    ),
    TipsAndTrickItem(
      line1: 'Gunakan latar yang mendukung suasana adegan.',
      line2: 'Perubahan latar membantu cerita terasa hidup.',
    ),
    TipsAndTrickItem(
      line1: 'Bangun ketegangan secara bertahap sebelum klimaks.',
      line2: 'Puncak konflik akan terasa lebih memuaskan.',
    ),
    TipsAndTrickItem(
      line1: 'Beri ciri khas pada tokoh agar mudah diingat.',
      line2: 'Satu kebiasaan unik bisa membuat karakter menonjol.',
    ),
    TipsAndTrickItem(
      line1: 'Gunakan pembuka dan penutup yang saling terhubung.',
      line2: 'Keterkaitan ini memberi rasa cerita yang utuh.',
    ),
    TipsAndTrickItem(
      line1: 'Variasikan tempo antara adegan cepat dan tenang.',
      line2: 'Ritme yang seimbang membuat pembaca tidak lelah.',
    ),
    TipsAndTrickItem(
      line1: 'Sisipkan detail visual yang mendukung tema.',
      line2: 'Detail kecil membantu dunia cerita lebih meyakinkan.',
    ),
    TipsAndTrickItem(
      line1: 'Jangan terlalu banyak karakter penting di awal.',
      line2: 'Fokus dulu pada tokoh inti agar mudah diikuti.',
    ),
    TipsAndTrickItem(
      line1: 'Buat masalah tokoh terasa personal dan relevan.',
      line2: 'Masalah yang dekat dengan emosi lebih mudah menyentuh.',
    ),
    TipsAndTrickItem(
      line1: 'Gunakan cliffhanger ringan di akhir babak.',
      line2: 'Pembaca akan terdorong lanjut ke bagian berikutnya.',
    ),
    TipsAndTrickItem(
      line1: 'Pastikan ending memberi perubahan pada tokoh utama.',
      line2: 'Perkembangan karakter membuat cerita lebih berkesan.',
    ),
    TipsAndTrickItem(
      line1: 'Ulangi motif visual tertentu untuk memperkuat pesan.',
      line2: 'Pengulangan terarah membuat tema lebih menempel.',
    ),
    TipsAndTrickItem(
      line1: 'Gunakan humor seperlunya untuk menyeimbangkan tensi.',
      line2: 'Kontras emosi membuat momen serius terasa lebih kuat.',
    ),
    TipsAndTrickItem(
      line1: 'Sederhanakan ide besar menjadi aksi yang konkret.',
      line2: 'Cerita yang mudah dibayangkan lebih mudah dinikmati.',
    ),
  ];

  // English tips
  static const List<TipsAndTrickItem> itemsEN = [
    TipsAndTrickItem(
      line1: 'Open your story with an event that triggers curiosity.',
      line2: 'Make readers want to know what happens on the next page.',
    ),
    TipsAndTrickItem(
      line1: 'Choose one main conflict to keep your plot focused.',
      line2: 'A clear conflict makes the story feel more powerful.',
    ),
    TipsAndTrickItem(
      line1: 'Use short, clear dialogue that fits each character.',
      line2: 'Avoid long paragraphs to keep the reading pace fast.',
    ),
    TipsAndTrickItem(
      line1: 'Give your protagonist a clear goal.',
      line2: 'A strong goal makes readers care about the character.',
    ),
    TipsAndTrickItem(
      line1: 'Add small surprises in the middle of the story.',
      line2: 'Light twists can increase reader emotions.',
    ),
    TipsAndTrickItem(
      line1: 'Make sure every panel serves a purpose in the plot.',
      line2: 'Avoid beautiful panels that don\'t advance the story.',
    ),
    TipsAndTrickItem(
      line1: 'Use backgrounds that support the scene\'s mood.',
      line2: 'Changing backgrounds helps the story feel alive.',
    ),
    TipsAndTrickItem(
      line1: 'Build tension gradually before the climax.',
      line2: 'The peak conflict will feel more satisfying.',
    ),
    TipsAndTrickItem(
      line1: 'Show character emotions through actions, not just narrative.',
      line2: 'Small gestures are often more powerful than words.',
    ),
    TipsAndTrickItem(
      line1: 'Give characters a unique trait so readers remember them.',
      line2: 'One unique habit can make a character stand out.',
    ),
    TipsAndTrickItem(
      line1: 'Connect your opening and closing scenes.',
      line2: 'This connection gives the story a sense of completeness.',
    ),
    TipsAndTrickItem(
      line1: 'Vary the pace between fast and calm scenes.',
      line2: 'Balanced rhythm keeps readers from getting tired.',
    ),
    TipsAndTrickItem(
      line1: 'Add visual details that support your theme.',
      line2: 'Small details help the story world feel more believable.',
    ),
    TipsAndTrickItem(
      line1: 'Don\'t introduce too many important characters early on.',
      line2: 'Focus on the main character so the story is easy to follow.',
    ),
    TipsAndTrickItem(
      line1: 'Make the character\'s problem feel personal and relevant.',
      line2: 'Problems close to emotions are easier to connect with.',
    ),
    TipsAndTrickItem(
      line1: 'Use light cliffhangers at the end of each act.',
      line2: 'Readers will be compelled to continue to the next part.',
    ),
    TipsAndTrickItem(
      line1: 'Ensure your ending shows change in the protagonist.',
      line2: 'Character development makes the story more memorable.',
    ),
    TipsAndTrickItem(
      line1: 'Repeat certain visual elements to reinforce your message.',
      line2: 'Directed repetition makes the theme stick better.',
    ),
    TipsAndTrickItem(
      line1: 'Use humor when needed to balance tension.',
      line2: 'Emotional contrast makes serious moments feel stronger.',
    ),
    TipsAndTrickItem(
      line1: 'Simplify big ideas into concrete actions.',
      line2: 'Stories that are easy to imagine are easier to enjoy.',
    ),
  ];

  static TipsAndTrickItem randomItem({String? languageCode}) {
    final items = _getItems(languageCode);
    if (items.isEmpty) {
      return const TipsAndTrickItem(
        line1: 'Create a clear main conflict to make your story strong.',
        line2: 'Use an ending that surprises readers to make the comic memorable.',
      );
    }
    return items[_random.nextInt(items.length)];
  }

  static List<TipsAndTrickItem> _getItems(String? languageCode) {
    // If language code is 'id' or contains 'id', use Indonesian
    if (languageCode == 'id' || languageCode?.contains('id') == true) {
      return itemsID;
    }
    // Default to English for other languages
    return itemsEN;
  }
}
