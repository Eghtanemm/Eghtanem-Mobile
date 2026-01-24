import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/home/data/models/like_response.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/features/video/data/models/videos_response.dart';
import 'package:retrofit/retrofit.dart';

part 'video_service.g.dart';

@RestApi(baseUrl: ApiEndpoints.baseUrl)
abstract class VideoService {
  factory VideoService(Dio dio) = _VideoService;

  @GET("/videos")
  Future<VideosResponse> getAllVideos();

  @GET("/video/{id}/stream")
  Future<Video> getOneVideo(@Path("id") int id);

  @POST("/videos/{id}/comments")
  @FormUrlEncoded()
  Future<Comment> addComment(
    @Path("id") int videoId,
    @Field("comment") String comment,
  );

  @PATCH("/videos/{id}/toggle-like")
  Future<LikeResponse> likeVideo(@Path("id") int videoId);
}

class VideoServiceImplementation implements VideoService {
  final Dio dio;
  late final VideoService _videoService;

  VideoServiceImplementation(this.dio) {
    _videoService = _VideoService(dio); // Initialize the actual service
  }

  @override
  Future<VideosResponse> getAllVideos() {
    return _videoService.getAllVideos();
  }

  @override
  Future<Video> getOneVideo(int id) {
    log('getOneVideo called with id: $id');
    return _videoService.getOneVideo(id);
  }

  @override
  Future<Comment> addComment(int videoId, String comment) {
    return _videoService.addComment(videoId, comment);
  }

  @override
  Future<LikeResponse> likeVideo(int videoId) {
    return _videoService.likeVideo(videoId);
  }
}
