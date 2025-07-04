import 'package:egtanem_application/features/hadith/data/models/chapter_model.dart';
import 'package:egtanem_application/features/hadith/data/models/hadith_model.dart';

// hadith_state.dart
abstract class HadithState {}
class HadithInitial extends HadithState {}
class HadithLoading extends HadithState {}
class ChaptersLoaded extends HadithState {
  final List<Chapter> chapters;
  ChaptersLoaded(this.chapters);
}
class HadithsLoaded extends HadithState {
  final List<Hadith> hadiths;
  final Set<int> likedHadiths;
  HadithsLoaded(this.hadiths, this.likedHadiths);
}
class HadithError extends HadithState {
  final String message;
  HadithError(this.message);
}