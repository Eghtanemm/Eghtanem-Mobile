import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:egtanem_application/core/errors/dio_error_handler.dart';
import 'package:egtanem_application/features/video/data/services/video_service.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../../../home/data/models/comment_model.dart';
import '../../../home/data/models/comments_response.dart';
import '../../../home/data/models/like_response.dart';
import '../models/video_model.dart';
import '../models/videos_response.dart';
import 'video_repository.dart';

class VideoRepositoryImpl implements VideoRepository {
  final VideoService _videoService;

  VideoRepositoryImpl(this._videoService);

  @override
  Future<VideosResponse> getAllVideos({int page = 1, int perPage = 10}) async {
    try {
      return await _videoService.getAllVideos(page: page, perPage: perPage);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<Video> getOneVideo(int id) async {
    try {
      if (kDebugMode) log('getOneVideo called with id: $id');
      return await _videoService.getOneVideo(id);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<List<Comment>> getComments(int videoId) async {
    try {
      final raw = await _videoService.getComments(videoId);
      return CommentsResponse.fromJson(raw).data;
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<Comment> addComment(
      {required int videoId, required String comment}) async {
    try {
      return await _videoService.addComment(videoId, comment);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<LikeResponse> likeVideo(int videoId) async {
    try {
      return await _videoService.likeVideo(videoId);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }

  @override
  Future<void> recordView(int videoId) async {
    try {
      await _videoService.recordView(videoId);
    } on DioException catch (e) {
      throw DioErrorHandler.fromDioException(e);
    }
  }
}
