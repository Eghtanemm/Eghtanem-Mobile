import 'package:egtanem_application/features/quran/data/models/quran_ayah.dart';
import 'package:egtanem_application/features/quran/data/models/quran_page_map.dart';
import 'package:egtanem_application/features/quran/data/models/quran_surah.dart';

class SurahPayload {
  final QuranSurah surah;
  final List<QuranAyah> ayahs;

  const SurahPayload({
    required this.surah,
    required this.ayahs,
  });
}

class PageAyahGroup {
  final int page;
  final List<QuranAyah> ayahs;

  const PageAyahGroup({
    required this.page,
    required this.ayahs,
  });
}

List<PageAyahGroup> groupAyahsByPage(List<QuranAyah> ayahs) {
  final groups = <PageAyahGroup>[];

  for (final ayah in ayahs) {
    final page = QuranPageMap.pageOf(ayah.surahNumber, ayah.ayahNumber) ?? 0;
    if (groups.isEmpty || groups.last.page != page) {
      groups.add(PageAyahGroup(page: page, ayahs: [ayah]));
    } else {
      groups.last.ayahs.add(ayah);
    }
  }

  return groups;
}
