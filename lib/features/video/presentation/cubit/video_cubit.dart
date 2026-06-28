import 'dart:developer';
import 'dart:math' as math;

import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/features/video/data/repositories/video_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'video_state.dart';

class VideoCubit extends Cubit<VideoState> {
  final VideoRepository _repository;

  VideoCubit(this._repository) : super(VideoInitial());

  Future<void> loadVideos() async {
    emit(VideoLoading());
    try {
      final videos = await _repository.getAllVideos();
      emit(VideoLoaded(videos));
    } catch (e) {
      log(e.toString());
      emit(VideoError(e.toString()));
    }
  }

  Future<void> likeVideo(int videoId) async {
    if (state is! VideoLoaded) return;

    final loaded = state as VideoLoaded;
    final snapshot = List<Video>.from(loaded.videos);

    final matches = snapshot.where((v) => v.id == videoId);
    if (matches.isEmpty) return;
    final target = matches.first;
    if (target.engagementOverview == null) return;

    final wasLiked = target.isLikedByViewer == true;
    final baseLikes = target.engagementOverview!.likes;

    final optimistic = snapshot
        .map((v) => v.id == videoId
            ? v.copyWith(
                likes: wasLiked ? math.max(0, baseLikes - 1) : baseLikes + 1,
                isLikedByViewer: !wasLiked,
              )
            : v)
        .toList();

    emit(VideoLoaded(optimistic));

    try {
      final response = await _repository.likeVideo(videoId);
      if (state is! VideoLoaded) return;
      final current = (state as VideoLoaded).videos;
      final synced = current.map((v) {
        if (v.id != videoId) return v;
        final newLikes = response.liked == wasLiked
            ? baseLikes
            : math.max(0, baseLikes + (response.liked ? 1 : -1));
        return v.copyWith(
          likes: newLikes,
          isLikedByViewer: response.liked,
        );
      }).toList();
      emit(VideoLoaded(synced));
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      emit(VideoLoaded(snapshot));
    }
  }

  Future<List<Comment>> getComments(int videoId) async {
    try {
      return await _repository.getComments(videoId);
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      rethrow;
    }
  }

  /// Optimistically bumps comment count for [videoId], rolls back on error.
  Future<Comment> addComment(int videoId, String content) async {
    final loaded = state is VideoLoaded ? state as VideoLoaded : null;
    final snapshot = loaded == null ? null : List<Video>.from(loaded.videos);

    if (snapshot != null) {
      final updated = snapshot
          .map((v) => v.id == videoId
              ? v.copyWith(
                  comments: (v.engagementOverview?.comments ?? 0) + 1,
                )
              : v)
          .toList();
      emit(VideoLoaded(updated));
    }

    try {
      return await _repository.addComment(
        videoId: videoId,
        comment: content,
      );
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      if (snapshot != null) {
        emit(VideoLoaded(snapshot));
      }
      rethrow;
    }
  }
}
