import 'package:bloc/bloc.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo.dart';
import 'package:equatable/equatable.dart';

part 'add_video_state.dart';

class AddVideoCubit extends Cubit<AddVideoState> {
  AddVideoCubit(this._profileRepo) : super(AddVideoInitial());
  final ProfileRepo _profileRepo;

  String? videoPath;

  Future<void> pickVideo() async {
    videoPath = await _profileRepo.pickVideo();
  }

  Future<void> addVideo(
      {required String title,
      required String description,
      String? image}) async {
    emit(AddVideoLoading());

    if (videoPath == null || videoPath!.isEmpty) {
      emit(const AddVideoFailure(errMess: 'يرجى اختيار فيديو أولاً'));
      return;
    }

    var result = await _profileRepo.addVideo(
        title: title,
        description: description,
        video: videoPath!,
        image: image);
    result.fold(
      (l) => emit(AddVideoFailure(errMess: l.message)),
      (r) => emit(AddVideoSuccess(succMess: r)),
    );
  }
}
