import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:egtanem_application/features/hadith/data/models/hadith_model.dart';
import 'package:egtanem_application/features/hadith/data/models/chapter_model.dart';
import 'package:egtanem_application/features/hadith/presentation/manager/hadith_cubit.dart/hadith_state.dart';

class HadithCubit extends Cubit<HadithState> {
  HadithCubit() : super(HadithInitial()) {
    _init();
  }

  late SharedPreferences _prefs;
  final Set<int> _likedHadiths = {};
  List<Chapter> _chapters = [];
  List<HadithModel> _allHadiths = [];

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadLikedHadiths();
    await loadChaptersAndHadiths();
  }

  Future<void> loadChaptersAndHadiths() async {
    emit(HadithLoading());
    try {
      final response =
          await rootBundle.loadString('assets/quran_metadata/ibnmajah.json');
      final data = json.decode(response);

      _chapters = (data['chapters'] as List)
          .map((json) => Chapter.fromJson(json))
          .toList();

      _allHadiths = (data['hadiths'] as List)
          .map((json) => HadithModel.fromJson(json))
          .toList();

      emit(ChaptersLoaded(_chapters));
    } catch (e) {
      emit(HadithError(e.toString()));
    }
  }

  Future<void> _loadLikedHadiths() async {
    final likedHadithStrings = _prefs.getStringList('likedHadiths');
    if (likedHadithStrings != null) {
      _likedHadiths.clear();
      _likedHadiths.addAll(likedHadithStrings.map(int.parse));
    }
  }

  Future<void> _saveLikedHadiths() async {
    await _prefs.setStringList(
        'likedHadiths', _likedHadiths.map((e) => e.toString()).toList());
  }

  void loadHadithsForChapter(int chapterId) {
    final chapterHadiths =
        _allHadiths.where((hadith) => hadith.chapterId == chapterId).toList();
    emit(HadithLoaded(chapterHadiths, _likedHadiths));
  }

  void showChapters() {
    emit(ChaptersLoaded(_chapters));
  }

  void toggleLike(int hadithId) {
    if (_likedHadiths.contains(hadithId)) {
      _likedHadiths.remove(hadithId);
    } else {
      _likedHadiths.add(hadithId);
    }

    _saveLikedHadiths();

    // Update current state if it's HadithsLoaded
    if (state is HadithLoaded) {
      final currentHadiths = (state as HadithLoaded).hadithList;
      emit(HadithLoaded(currentHadiths, _likedHadiths));
    }
  }

  List<HadithModel> getLikedHadiths() {
    return _allHadiths
        .where((hadith) => _likedHadiths.contains(hadith.id))
        .toList();
  }

  // Add this method to get all hadiths for the liked screen
  void loadAllHadithsForLikedScreen() {
    emit(HadithLoaded(_allHadiths, _likedHadiths));
  }
}
