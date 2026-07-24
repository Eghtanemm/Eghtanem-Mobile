import 'package:dartz/dartz.dart';
import 'package:egtanem_application/core/errors/exceptions.dart';
import 'package:egtanem_application/features/profile/data/models/video_model.dart';

abstract class ProfileRepo {
  Future<String?> pickVideo();

  Future<Either<AppException, String>> addVideo({
    required String title,
    required String description,
    required String video,
    String? image,
    void Function(double progress)? onProgress,
  });

  Future<Either<AppException, List<VideoModel>>> getMyVideos();
}
