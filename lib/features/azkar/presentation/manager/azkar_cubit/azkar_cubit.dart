import 'package:egtanem_application/features/azkar/data/models/azkar_json.dart';
import 'package:egtanem_application/features/azkar/presentation/manager/azkar_cubit/azkar_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AzkarCubit extends Cubit<AzkarState> {
  AzkarCubit(this._azkarService) : super(AzkarInitial());

  final AzkarService _azkarService;

  Future<void> loadAzkar() async {
    emit(AzkarLoading());
    try {
      final categories = await _azkarService.loadAzkar();
      emit(AzkarLoaded(categories));
    } catch (e) {
      emit(AzkarError(e.toString()));
    }
  }
}
