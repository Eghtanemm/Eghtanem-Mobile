enum QuranReaderLayout {
  tafsir,
  mushaf,
  decoratedMushaf;

  static QuranReaderLayout fromName(String? name) {
    return QuranReaderLayout.values.firstWhere(
      (layout) => layout.name == name,
      orElse: () => QuranReaderLayout.tafsir,
    );
  }
}

class QuranSettings {
  final double fontSize;
  final int lastSurah;
  final int lastAyah;
  final String defaultReciter;
  final QuranReaderLayout readerLayout;

  const QuranSettings({
    required this.fontSize,
    required this.lastSurah,
    required this.lastAyah,
    required this.defaultReciter,
    required this.readerLayout,
  });

  static const defaults = QuranSettings(
    fontSize: 24,
    lastSurah: 1,
    lastAyah: 1,
    defaultReciter: 'بدون قارئ',
    readerLayout: QuranReaderLayout.tafsir,
  );

  QuranSettings copyWith({
    double? fontSize,
    int? lastSurah,
    int? lastAyah,
    String? defaultReciter,
    QuranReaderLayout? readerLayout,
  }) {
    return QuranSettings(
      fontSize: fontSize ?? this.fontSize,
      lastSurah: lastSurah ?? this.lastSurah,
      lastAyah: lastAyah ?? this.lastAyah,
      defaultReciter: defaultReciter ?? this.defaultReciter,
      readerLayout: readerLayout ?? this.readerLayout,
    );
  }
}
