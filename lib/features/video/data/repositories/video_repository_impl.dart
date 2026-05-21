import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:egtanem_application/features/video/data/services/video_service.dart';
import '../../../home/data/models/comment_model.dart';
import '../../../home/data/models/like_response.dart';
import '../models/video_model.dart';
import 'video_repository.dart';
import '../../../../core/errors/exceptions.dart';

class VideoRepositoryImpl implements VideoRepository {
  final VideoService _videoService;

  VideoRepositoryImpl(this._videoService);

  @override
  Future<List<Video>> getAllVideos() async {
    try {
      final response = await _videoService.getAllVideos();
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  @override
  Future<Video> getOneVideo(int id) async {
    try {
      log('getOneVideo called with id: $id');
      return await _videoService.getOneVideo(id);
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  @override
  Future<List<Comment>> getComments(int videoId) async {
    try {
      final response = await _videoService.getComments(videoId);
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  @override
  Future<Comment> addComment(
      {required int videoId, required String comment}) async {
    try {
      return await _videoService.addComment(videoId, comment);
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  @override
  Future<LikeResponse> likeVideo(int videoId) async {
    try {
      return await _videoService.likeVideo(videoId);
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  dynamic _handleDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final errorData = _errorData(e.response?.data);

    if (statusCode == 422) {
      final errors = errorData?['errors'] ?? 'Validation error';
      if (errors is Map<String, dynamic>) {
        throw ValidationException(errors);
      }
      throw ValidationException(null, errors.toString());
    }

    final message = errorData?['message'] ?? 'Failed to connect to server';

    if (statusCode == 401) {
      throw UnauthorizedException(message);
    }

    throw ServerException(
      message: message,
      statusCode: statusCode,
      dioException: e,
    );
  }

  Map<String, dynamic>? _errorData(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }
}
