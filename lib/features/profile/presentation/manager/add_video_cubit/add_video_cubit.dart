import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo.dart';
import 'package:equatable/equatable.dart';

part 'add_video_state.dart';

class AddVideoCubit extends Cubit<AddVideoState> {
  AddVideoCubit(this._profileRepo, this._analytics) : super(AddVideoInitial());
  final ProfileRepo _profileRepo;
  final AnalyticsService _analytics;

  /// Uploads larger than this are rejected client-side instead of letting
  /// the user wait through a multi-minute upload only to have the server
  /// reject it (or time out) anyway.
  static const int maxVideoSizeBytes = 200 * 1024 * 1024; // 200 MB
  static const int minTitleLength = 3;
  static const int maxTitleLength = 100;
  static const int maxDescriptionLength = 500;

  String? videoPath;

  Future<void> pickVideo() async {
    videoPath = await _profileRepo.pickVideo();
  }

  Future<void> addVideo({
    required String title,
    required String description,
    String? image,
  }) async {
    final path = videoPath;
    if (path == null || path.isEmpty) {
      emit(const AddVideoFailure(errMess: 'يرجى اختيار فيديو أولاً'));
      return;
    }

    final validationError = await _validate(
      title: title,
      description: description,
      videoPath: path,
    );
    if (validationError != null) {
      emit(AddVideoFailure(errMess: validationError));
      return;
    }

    emit(const AddVideoUploading(progress: 0));

    final result = await _profileRepo.addVideo(
      title: title.trim(),
      description: description.trim(),
      video: path,
      image: image,
      onProgress: (progress) => emit(AddVideoUploading(progress: progress)),
    );
    result.fold(
      (l) {
        _analytics.logVideoUploadFailed();
        emit(AddVideoFailure(errMess: l.message));
      },
      (r) {
        _analytics.logVideoUpload();
        emit(AddVideoSuccess(succMess: r));
      },
    );
  }

  Future<String?> _validate({
    required String title,
    required String description,
    required String videoPath,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.length < minTitleLength) {
      return 'العنوان قصير جداً — على الأقل $minTitleLength أحرف';
    }
    if (trimmedTitle.length > maxTitleLength) {
      return 'العنوان طويل جداً — بحد أقصى $maxTitleLength حرفاً';
    }
    final trimmedDescription = description.trim();
    if (trimmedDescription.isEmpty) {
      return 'الوصف مطلوب';
    }
    if (trimmedDescription.length > maxDescriptionLength) {
      return 'الوصف طويل جداً — بحد أقصى $maxDescriptionLength حرفاً';
    }

    try {
      final size = await File(videoPath).length();
      if (size > maxVideoSizeBytes) {
        final maxMb = (maxVideoSizeBytes / (1024 * 1024)).round();
        return 'حجم الفيديو يتجاوز الحد المسموح ($maxMb ميجابايت)';
      }
    } catch (_) {
      return 'تعذّر قراءة ملف الفيديو، حاول اختياره مجدداً';
    }

    return null;
  }
}
