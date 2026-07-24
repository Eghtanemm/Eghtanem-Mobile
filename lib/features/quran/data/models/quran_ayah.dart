class QuranAyah {
  final int id;
  final int surahNumber;
  final int ayahNumber;
  final String verseKey;
  final String text;

  const QuranAyah({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.verseKey,
    required this.text,
  });

  factory QuranAyah.fromMap(Map<String, Object?> map) {
    return QuranAyah(
      id: map['id'] as int,
      surahNumber: map['surah_number'] as int,
      ayahNumber: map['ayah_number'] as int,
      verseKey: map['verse_key'] as String,
      text: map['text'] as String,
    );
  }
}
