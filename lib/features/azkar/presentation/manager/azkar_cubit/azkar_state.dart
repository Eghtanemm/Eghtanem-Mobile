import 'package:egtanem_application/features/azkar/data/models/azkar_json.dart';

abstract class AzkarState {}

class AzkarInitial extends AzkarState {}

class AzkarLoading extends AzkarState {}

class AzkarLoaded extends AzkarState {
  final List<Category> categories;
  AzkarLoaded(this.categories);
}

class AzkarError extends AzkarState {
  final String message;
  AzkarError(this.message);
}
