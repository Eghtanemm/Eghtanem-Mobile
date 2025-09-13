import 'package:egtanem_application/features/hadith/data/models/chapter_model.dart';
import 'package:egtanem_application/features/hadith/data/models/hadith_model.dart';

abstract class HadithState {}

class HadithInitial extends HadithState {}

class HadithLoading extends HadithState {}

class HadithLoaded extends HadithState {
  final List<HadithModel> hadithList;
  final Set<int> likedHadithList;
  HadithLoaded(this.hadithList, this.likedHadithList);
}

class HadithError extends HadithState {
  final String message;
  HadithError(this.message);
}

class ChaptersLoaded extends HadithState {
  final List<Chapter> chapters;
  ChaptersLoaded(this.chapters);
}
