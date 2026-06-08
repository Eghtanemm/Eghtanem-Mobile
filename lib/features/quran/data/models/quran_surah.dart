class QuranSurah {
  final int id;
  final String nameAr;
  final String nameEn;
  final int ayahCount;
  final String revelationType;

  const QuranSurah({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.ayahCount,
    required this.revelationType,
  });

  factory QuranSurah.fromMap(Map<String, Object?> map) {
    return QuranSurah(
      id: map['id'] as int,
      nameAr: map['name_ar'] as String,
      nameEn: map['name_en'] as String,
      ayahCount: map['ayah_count'] as int,
      revelationType: map['revelation_type'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'ayah_count': ayahCount,
      'revelation_type': revelationType,
    };
  }
}
