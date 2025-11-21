import 'package:dartz/dartz.dart';
import 'package:egtanem_application/core/errors/exceptions.dart';
import 'package:egtanem_application/features/profile/data/models/my_videos.dart';

abstract class ProfileRepo {
  Future<String?> pickVideo();

  Future<Either<AppException, String>> addVideo(
      {required String token,
      required String title,
      required String description,
      required String video,
      required String? image});

  Future<Either<AppException, List<MyVideos>>> getMyVideos(
      {required String token});
}
