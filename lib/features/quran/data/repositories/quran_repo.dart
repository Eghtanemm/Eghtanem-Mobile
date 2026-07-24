import 'dart:io';

import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/utilities/search_normalizer.dart';
import 'package:egtanem_application/features/quran/data/models/quran_ayah.dart';
import 'package:egtanem_application/features/quran/data/models/quran_settings.dart';
import 'package:egtanem_application/features/quran/data/models/quran_surah.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class QuranRepository {
  static const _assetPath = 'assets/quran_metadata/quran-metadata-ayah.sqlite';
  static const _databaseName = 'quran-metadata-ayah.sqlite';
  static Database? _database;

  Future<List<QuranSurah>> getAllSurahs() async {
    final db = await _db;
    final rows = await db.query('surahs', orderBy: 'id ASC');
    return rows.map(QuranSurah.fromMap).toList();
  }

  Future<QuranSurah?> getSurah(int id) async {
    final db = await _db;
    final rows = await db.query(
      'surahs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return QuranSurah.fromMap(rows.first);
  }

  Future<List<QuranAyah>> getAyahs(int surahId) async {
    final db = await _db;
    final rows = await db.query(
      'verses',
      where: 'surah_number = ?',
      whereArgs: [surahId],
      orderBy: 'ayah_number ASC',
    );
    return rows.map(QuranAyah.fromMap).toList();
  }

  Future<List<QuranAyah>> search(String query) async {
    final normalizedQuery = normalizeSearchText(query);
    if (normalizedQuery.isEmpty) return [];

    final db = await _db;
    final rows = await db.query(
      'verses',
      orderBy: 'surah_number ASC, ayah_number ASC',
    );

    return rows
        .map(QuranAyah.fromMap)
        .where((ayah) {
          final normalizedText = normalizeSearchText(ayah.text);
          return normalizedText.contains(normalizedQuery) ||
              ayah.verseKey.contains(normalizedQuery);
        })
        .take(100)
        .toList();
  }

  Future<QuranSettings> getSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final fontSize = preferences.getDouble(Constants.quranFontSize);
    final lastSurah = preferences.getInt(Constants.quranLastSurah);
    final lastAyah = preferences.getInt(Constants.quranLastAyah);
    final defaultReciter = preferences.getString(Constants.quranDefaultReciter);
    final readerLayout = preferences.getString(Constants.quranReaderLayout);

    return QuranSettings(
      fontSize: fontSize ?? QuranSettings.defaults.fontSize,
      lastSurah: _validSurah(lastSurah ?? QuranSettings.defaults.lastSurah),
      lastAyah:
          (lastAyah ?? QuranSettings.defaults.lastAyah).clamp(1, 286).toInt(),
      defaultReciter: defaultReciter ?? QuranSettings.defaults.defaultReciter,
      readerLayout: QuranReaderLayout.fromName(readerLayout),
    );
  }

  Future<void> saveFontSize(double fontSize) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(
      Constants.quranFontSize,
      fontSize.clamp(18, 36).toDouble(),
    );
  }

  Future<void> saveLastRead({
    required int surah,
    required int ayah,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(Constants.quranLastSurah, _validSurah(surah));
    await preferences.setInt(
        Constants.quranLastAyah, ayah.clamp(1, 286).toInt());
  }

  Future<void> saveDefaultReciter(String reciter) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(Constants.quranDefaultReciter, reciter);
  }

  Future<void> saveReaderLayout(QuranReaderLayout layout) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(Constants.quranReaderLayout, layout.name);
  }

  Future<Set<String>> getFavoriteVerseKeys() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(Constants.quranFavoriteAyahs) ??
            const <String>[])
        .toSet();
  }

  Future<bool> toggleFavorite(QuranAyah ayah) async {
    final preferences = await SharedPreferences.getInstance();
    final favorites =
        (preferences.getStringList(Constants.quranFavoriteAyahs) ??
                const <String>[])
            .toSet();

    final isNowFavorite = favorites.add(ayah.verseKey);
    if (!isNowFavorite) favorites.remove(ayah.verseKey);

    await preferences.setStringList(
      Constants.quranFavoriteAyahs,
      favorites.toList()..sort(),
    );
    return isNowFavorite;
  }

  Future<List<QuranAyah>> getFavoriteAyahs() async {
    final favorites = await getFavoriteVerseKeys();
    if (favorites.isEmpty) return [];

    final db = await _db;
    final rows = await db.query(
      'verses',
      orderBy: 'surah_number ASC, ayah_number ASC',
    );

    return rows
        .map(QuranAyah.fromMap)
        .where((ayah) => favorites.contains(ayah.verseKey))
        .toList();
  }

  Future<Database> get _db async {
    final existing = _database;
    if (existing != null) return existing;

    final databasesPath = await getDatabasesPath();
    final dbPath = '$databasesPath${Platform.pathSeparator}$_databaseName';
    final dbFile = File(dbPath);

    if (!await dbFile.exists()) {
      await dbFile.parent.create(recursive: true);
      final data = await rootBundle.load(_assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await dbFile.writeAsBytes(bytes, flush: true);
    }

    _database = await openDatabase(
      dbPath,
      version: 1,
      onOpen: _prepareDatabase,
    );
    return _database!;
  }

  Future<void> _prepareDatabase(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS surahs (
        id INTEGER PRIMARY KEY,
        name_ar TEXT NOT NULL,
        name_en TEXT NOT NULL,
        ayah_count INTEGER NOT NULL,
        revelation_type TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_verses_surah_number '
      'ON verses(surah_number)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_verses_verse_key ON verses(verse_key)',
    );

    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM surahs'),
        ) ??
        0;

    if (count == _surahSeeds.length) return;

    await db.transaction((transaction) async {
      await transaction.delete('surahs');
      final batch = transaction.batch();
      for (final seed in _surahSeeds) {
        batch.insert(
          'surahs',
          QuranSurah(
            id: seed.id,
            nameAr: Constants.suraNames[seed.id - 1],
            nameEn: seed.nameEn,
            ayahCount: seed.ayahCount,
            revelationType: seed.revelationType,
          ).toMap(),
        );
      }
      await batch.commit(noResult: true);
    });
  }

  int _validSurah(int value) {
    return value.clamp(1, Constants.suraNames.length).toInt();
  }
}

class _SurahSeed {
  final int id;
  final String nameEn;
  final int ayahCount;
  final String revelationType;

  const _SurahSeed(
    this.id,
    this.nameEn,
    this.ayahCount,
    this.revelationType,
  );
}

const _makki = 'مكية';
const _madani = 'مدنية';

const _surahSeeds = <_SurahSeed>[
  _SurahSeed(1, 'Al-Fatihah', 7, _makki),
  _SurahSeed(2, 'Al-Baqarah', 286, _madani),
  _SurahSeed(3, 'Ali Imran', 200, _madani),
  _SurahSeed(4, 'An-Nisa', 176, _madani),
  _SurahSeed(5, 'Al-Maidah', 120, _madani),
  _SurahSeed(6, 'Al-Anam', 165, _makki),
  _SurahSeed(7, 'Al-Araf', 206, _makki),
  _SurahSeed(8, 'Al-Anfal', 75, _madani),
  _SurahSeed(9, 'At-Tawbah', 129, _madani),
  _SurahSeed(10, 'Yunus', 109, _makki),
  _SurahSeed(11, 'Hud', 123, _makki),
  _SurahSeed(12, 'Yusuf', 111, _makki),
  _SurahSeed(13, 'Ar-Rad', 43, _madani),
  _SurahSeed(14, 'Ibrahim', 52, _makki),
  _SurahSeed(15, 'Al-Hijr', 99, _makki),
  _SurahSeed(16, 'An-Nahl', 128, _makki),
  _SurahSeed(17, 'Al-Isra', 111, _makki),
  _SurahSeed(18, 'Al-Kahf', 110, _makki),
  _SurahSeed(19, 'Maryam', 98, _makki),
  _SurahSeed(20, 'Taha', 135, _makki),
  _SurahSeed(21, 'Al-Anbiya', 112, _makki),
  _SurahSeed(22, 'Al-Hajj', 78, _madani),
  _SurahSeed(23, 'Al-Muminun', 118, _makki),
  _SurahSeed(24, 'An-Nur', 64, _madani),
  _SurahSeed(25, 'Al-Furqan', 77, _makki),
  _SurahSeed(26, 'Ash-Shuara', 227, _makki),
  _SurahSeed(27, 'An-Naml', 93, _makki),
  _SurahSeed(28, 'Al-Qasas', 88, _makki),
  _SurahSeed(29, 'Al-Ankabut', 69, _makki),
  _SurahSeed(30, 'Ar-Rum', 60, _makki),
  _SurahSeed(31, 'Luqman', 34, _makki),
  _SurahSeed(32, 'As-Sajdah', 30, _makki),
  _SurahSeed(33, 'Al-Ahzab', 73, _madani),
  _SurahSeed(34, 'Saba', 54, _makki),
  _SurahSeed(35, 'Fatir', 45, _makki),
  _SurahSeed(36, 'Ya-Sin', 83, _makki),
  _SurahSeed(37, 'As-Saffat', 182, _makki),
  _SurahSeed(38, 'Sad', 88, _makki),
  _SurahSeed(39, 'Az-Zumar', 75, _makki),
  _SurahSeed(40, 'Ghafir', 85, _makki),
  _SurahSeed(41, 'Fussilat', 54, _makki),
  _SurahSeed(42, 'Ash-Shuraa', 53, _makki),
  _SurahSeed(43, 'Az-Zukhruf', 89, _makki),
  _SurahSeed(44, 'Ad-Dukhan', 59, _makki),
  _SurahSeed(45, 'Al-Jathiyah', 37, _makki),
  _SurahSeed(46, 'Al-Ahqaf', 35, _makki),
  _SurahSeed(47, 'Muhammad', 38, _madani),
  _SurahSeed(48, 'Al-Fath', 29, _madani),
  _SurahSeed(49, 'Al-Hujurat', 18, _madani),
  _SurahSeed(50, 'Qaf', 45, _makki),
  _SurahSeed(51, 'Adh-Dhariyat', 60, _makki),
  _SurahSeed(52, 'At-Tur', 49, _makki),
  _SurahSeed(53, 'An-Najm', 62, _makki),
  _SurahSeed(54, 'Al-Qamar', 55, _makki),
  _SurahSeed(55, 'Ar-Rahman', 78, _madani),
  _SurahSeed(56, 'Al-Waqiah', 96, _makki),
  _SurahSeed(57, 'Al-Hadid', 29, _madani),
  _SurahSeed(58, 'Al-Mujadilah', 22, _madani),
  _SurahSeed(59, 'Al-Hashr', 24, _madani),
  _SurahSeed(60, 'Al-Mumtahanah', 13, _madani),
  _SurahSeed(61, 'As-Saff', 14, _madani),
  _SurahSeed(62, 'Al-Jumuah', 11, _madani),
  _SurahSeed(63, 'Al-Munafiqun', 11, _madani),
  _SurahSeed(64, 'At-Taghabun', 18, _madani),
  _SurahSeed(65, 'At-Talaq', 12, _madani),
  _SurahSeed(66, 'At-Tahrim', 12, _madani),
  _SurahSeed(67, 'Al-Mulk', 30, _makki),
  _SurahSeed(68, 'Al-Qalam', 52, _makki),
  _SurahSeed(69, 'Al-Haqqah', 52, _makki),
  _SurahSeed(70, 'Al-Maarij', 44, _makki),
  _SurahSeed(71, 'Nuh', 28, _makki),
  _SurahSeed(72, 'Al-Jinn', 28, _makki),
  _SurahSeed(73, 'Al-Muzzammil', 20, _makki),
  _SurahSeed(74, 'Al-Muddaththir', 56, _makki),
  _SurahSeed(75, 'Al-Qiyamah', 40, _makki),
  _SurahSeed(76, 'Al-Insan', 31, _madani),
  _SurahSeed(77, 'Al-Mursalat', 50, _makki),
  _SurahSeed(78, 'An-Naba', 40, _makki),
  _SurahSeed(79, 'An-Naziat', 46, _makki),
  _SurahSeed(80, 'Abasa', 42, _makki),
  _SurahSeed(81, 'At-Takwir', 29, _makki),
  _SurahSeed(82, 'Al-Infitar', 19, _makki),
  _SurahSeed(83, 'Al-Mutaffifin', 36, _makki),
  _SurahSeed(84, 'Al-Inshiqaq', 25, _makki),
  _SurahSeed(85, 'Al-Buruj', 22, _makki),
  _SurahSeed(86, 'At-Tariq', 17, _makki),
  _SurahSeed(87, 'Al-Ala', 19, _makki),
  _SurahSeed(88, 'Al-Ghashiyah', 26, _makki),
  _SurahSeed(89, 'Al-Fajr', 30, _makki),
  _SurahSeed(90, 'Al-Balad', 20, _makki),
  _SurahSeed(91, 'Ash-Shams', 15, _makki),
  _SurahSeed(92, 'Al-Layl', 21, _makki),
  _SurahSeed(93, 'Ad-Duhaa', 11, _makki),
  _SurahSeed(94, 'Ash-Sharh', 8, _makki),
  _SurahSeed(95, 'At-Tin', 8, _makki),
  _SurahSeed(96, 'Al-Alaq', 19, _makki),
  _SurahSeed(97, 'Al-Qadr', 5, _makki),
  _SurahSeed(98, 'Al-Bayyinah', 8, _madani),
  _SurahSeed(99, 'Az-Zalzalah', 8, _madani),
  _SurahSeed(100, 'Al-Adiyat', 11, _makki),
  _SurahSeed(101, 'Al-Qariah', 11, _makki),
  _SurahSeed(102, 'At-Takathur', 8, _makki),
  _SurahSeed(103, 'Al-Asr', 3, _makki),
  _SurahSeed(104, 'Al-Humazah', 9, _makki),
  _SurahSeed(105, 'Al-Fil', 5, _makki),
  _SurahSeed(106, 'Quraysh', 4, _makki),
  _SurahSeed(107, 'Al-Maun', 7, _makki),
  _SurahSeed(108, 'Al-Kawthar', 3, _makki),
  _SurahSeed(109, 'Al-Kafirun', 6, _makki),
  _SurahSeed(110, 'An-Nasr', 3, _madani),
  _SurahSeed(111, 'Al-Masad', 5, _makki),
  _SurahSeed(112, 'Al-Ikhlas', 4, _makki),
  _SurahSeed(113, 'Al-Falaq', 5, _makki),
  _SurahSeed(114, 'An-Nas', 6, _makki),
];
