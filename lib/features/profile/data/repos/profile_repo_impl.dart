import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/core/errors/dio_error_handler.dart';
import 'package:egtanem_application/core/errors/exceptions.dart';
import 'package:egtanem_application/core/utilities/api_service.dart';
import 'package:egtanem_application/features/profile/data/models/video_model.dart';
import 'package:egtanem_application/features/profile/data/repos/profile_repo.dart';
import 'package:image_picker/image_picker.dart';

class ProfileRepoImpl extends ProfileRepo {
  final ApiService _apiService;
  ProfileRepoImpl(this._apiService);

  @override
  Future<String?> pickVideo() async {
    final XFile? file =
        await ImagePicker().pickVideo(source: ImageSource.gallery);
    return file?.path;
  }

  @override
  Future<Either<AppException, String>> addVideo({
    required String title,
    required String description,
    required String video,
    String? image,
    void Function(double progress)? onProgress,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "title": title,
        "description": description,
        "video": await MultipartFile.fromFile(video, filename: "video.mp4"),
        if (image != null)
          "thumbnail":
              await MultipartFile.fromFile(image, filename: "image.jpg")
      });

      var response = await _apiService.post(
        endPoint: ApiEndpoints.addVideo,
        data: formData,
        onSendProgress: (sent, total) {
          if (total <= 0 || onProgress == null) return;
          onProgress(sent / total);
        },
      );

      return right(response.data['message']);
    } catch (e) {
      if (e is DioException) {
        return left(DioErrorHandler.fromDioException(e));
      }
      return left(AppException(e.toString()));
    }
  }

  @override
  Future<Either<AppException, List<VideoModel>>> getMyVideos() async {
    try {
      var response = await _apiService.get(endPoint: ApiEndpoints.myVideos);

      final List<VideoModel> videos = [];
      for (var item in response['data']) {
        videos.add(VideoModel.fromJson(item));
      }
      return right(videos);
    } catch (e) {
      if (e is DioException) {
        return left(DioErrorHandler.fromDioException(e));
      }
      return left(AppException(e.toString()));
    }
  }
}
