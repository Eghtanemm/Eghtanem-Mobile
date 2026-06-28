import 'package:bloc/bloc.dart';
import 'package:egtanem_application/features/profile/data/models/video_model.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo.dart';
import 'package:equatable/equatable.dart';

part 'my_videos_state.dart';

class MyVideosCubit extends Cubit<MyVideosState> {
  MyVideosCubit(this._profileRepo) : super(MyVideosInitial());

  final ProfileRepo _profileRepo;

  Future<void> getMyVideos() async {
    emit(MyVideosLoading());

    final result = await _profileRepo.getMyVideos();
    result.fold(
      (l) => emit(MyVideosFailure(errMess: l.message)),
      (r) => emit(MyVideosSuccess(videos: r)),
    );
  }
}
