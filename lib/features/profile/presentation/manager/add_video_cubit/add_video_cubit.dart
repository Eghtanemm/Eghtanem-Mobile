import 'package:bloc/bloc.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/core/utilities/session_manager.dart';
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
    String? token = await SecureStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      await SessionManager.handleUnauthorized();
      emit(const AddVideoFailure(errMess: 'يرجى تسجيل الدخول مرة أخرى'));
      return;
    }

    if (videoPath == null || videoPath!.isEmpty) {
      emit(const AddVideoFailure(errMess: 'يرجى اختيار فيديو أولاً'));
      return;
    }

    var result = await _profileRepo.addVideo(
        token: token,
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
