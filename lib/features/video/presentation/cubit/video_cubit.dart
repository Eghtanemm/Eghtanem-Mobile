import 'dart:developer';
import 'dart:math' as math;

import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/features/video/data/repositories/video_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';

part 'video_state.dart';

class VideoCubit extends Cubit<VideoState> {
  final VideoRepository _repository;

  VideoCubit(this._repository) : super(VideoInitial());

  static const int _perPage = 10;

  /// Highest page successfully loaded.
  int _page = 1;
  bool _hasMore = true;
  bool _isFetchingPage = false;
  int _feedRevision = 0;
  final Set<int> _loadedVideoIds = {};

  void _logError(String message, [StackTrace? stackTrace]) {
    if (kDebugMode) log(message, stackTrace: stackTrace);
  }

  /// Last-viewed page index in the feed. Not part of [VideoState] (it isn't
  /// something the UI reacts to) — it just lets the feed screen restore the
  /// user's scroll position after they switch tabs and come back, instead of
  /// rebuilding the PageView back at index 0 every time.
  int currentPageIndex = 0;

  void updateCurrentPage(int index) {
    currentPageIndex = index;
  }

  /// Loads the feed. When [focusVideoId] is set (e.g. opened from a shared
  /// deep link) and that video isn't already in the feed, it is fetched
  /// individually and prepended so the deep link actually lands on the
  /// requested video instead of the general feed.
  Future<void> loadVideos({int? focusVideoId}) async {
    emit(VideoLoading());
    try {
      _page = 1;
      final response =
          await _repository.getAllVideos(page: 1, perPage: _perPage);
      var videos = response.data.where((v) => v.id != null).toList();

      if (focusVideoId != null && !videos.any((v) => v.id == focusVideoId)) {
        try {
          final focused = await _repository.getOneVideo(focusVideoId);
          videos = [focused, ...videos];
        } catch (e, st) {
          _logError('Failed to load focused video $focusVideoId: $e', st);
        }
      }

      _hasMore = response.hasMore;
      _loadedVideoIds
        ..clear()
        ..addAll(videos.map((v) => v.id!));
      _feedRevision++;
      emit(VideoLoaded(
        videos,
        hasMore: _hasMore,
        feedRevision: _feedRevision,
      ));
    } catch (e) {
      _logError(e.toString());
      emit(VideoError(e.toString()));
    }
  }

  /// Fetches the next page and appends unique videos. Failures leave the
  /// current feed on screen (no [VideoError]) so a mid-scroll network blip
  /// doesn't replace the PageView with an error screen.
  Future<void> loadMoreVideos() async {
    if (state is! VideoLoaded) return;
    if (_isFetchingPage || !_hasMore) return;

    final loaded = state as VideoLoaded;
    // Discard this fetch if refresh/loadVideos replaces the feed while we're
    // in flight — otherwise we'd append an old page onto the new list.
    final revisionAtStart = loaded.feedRevision;
    _isFetchingPage = true;
    emit(loaded.copyWith(isLoadingMore: true));

    try {
      final response = await _repository.getAllVideos(
        page: _page + 1,
        perPage: _perPage,
      );

      if (state is! VideoLoaded) return;
      final current = state as VideoLoaded;
      if (current.feedRevision != revisionAtStart) return;

      final fresh = response.data
          .where((v) => v.id != null && !_loadedVideoIds.contains(v.id))
          .toList();

      _page++;
      _hasMore = response.hasMore;
      _loadedVideoIds.addAll(fresh.map((v) => v.id!));

      emit(current.copyWith(
        videos: [...current.videos, ...fresh],
        hasMore: _hasMore,
        isLoadingMore: false,
      ));
    } catch (e, st) {
      _logError('Failed to load more videos: $e', st);
      if (state is VideoLoaded) {
        final current = state as VideoLoaded;
        // Don't clear a spinner that belongs to a newer feed revision.
        if (current.feedRevision == revisionAtStart) {
          emit(current.copyWith(isLoadingMore: false));
        }
      }
    } finally {
      _isFetchingPage = false;
    }
  }

  /// Re-fetches the feed for a pull-to-refresh gesture without going
  /// through [VideoLoading] — that would tear down and rebuild the whole
  /// PageView (losing scroll position and every card's controller) just to
  /// show a full-screen skeleton for what should feel like a quick, local
  /// refresh. On failure, the current feed is left untouched.
  Future<void> refreshVideos() async {
    try {
      final response =
          await _repository.getAllVideos(page: 1, perPage: _perPage);
      final videos = response.data.where((v) => v.id != null).toList();

      _page = 1;
      _hasMore = response.hasMore;
      _loadedVideoIds
        ..clear()
        ..addAll(videos.map((v) => v.id!));
      currentPageIndex = 0;
      _feedRevision++;

      emit(VideoLoaded(
        videos,
        hasMore: _hasMore,
        feedRevision: _feedRevision,
      ));
    } catch (e, st) {
      _logError('Failed to refresh feed: $e', st);
    }
  }

  /// videoIds with a like request currently in flight — guards against
  /// rapid double-taps firing overlapping toggle-like requests, which
  /// previously could flip the like state twice and desync the counter.
  final Set<int> _likesInFlight = {};

  Future<void> likeVideo(int videoId) async {
    if (state is! VideoLoaded) return;
    if (_likesInFlight.contains(videoId)) return;

    final loaded = state as VideoLoaded;
    final matches = loaded.videos.where((v) => v.id == videoId);
    if (matches.isEmpty) return;
    final target = matches.first;
    if (target.engagementOverview == null) return;

    final wasLiked = target.isLikedByViewer == true;
    final baseLikes = target.engagementOverview!.likes;

    _likesInFlight.add(videoId);
    _updateVideo(
      videoId,
      (v) => v.copyWith(
        likes: wasLiked ? math.max(0, baseLikes - 1) : baseLikes + 1,
        isLikedByViewer: !wasLiked,
      ),
    );

    try {
      final response = await _repository.likeVideo(videoId);
      final newLikes = response.liked == wasLiked
          ? baseLikes
          : math.max(0, baseLikes + (response.liked ? 1 : -1));
      _updateVideo(
        videoId,
        (v) => v.copyWith(likes: newLikes, isLikedByViewer: response.liked),
      );
    } catch (e, st) {
      _logError(e.toString(), st);
      // Roll back only this video's like state, not the whole feed, so any
      // other likes/comments that landed while this request was in flight
      // are preserved.
      _updateVideo(
        videoId,
        (v) => v.copyWith(likes: baseLikes, isLikedByViewer: wasLiked),
      );
    } finally {
      _likesInFlight.remove(videoId);
    }
  }

  /// Applies [update] to the video matching [videoId] in the current state,
  /// leaving every other video untouched. No-ops if the feed isn't loaded or
  /// the video is no longer present.
  void _updateVideo(int videoId, Video Function(Video) update) {
    if (state is! VideoLoaded) return;
    final loaded = state as VideoLoaded;
    final current = loaded.videos;
    if (!current.any((v) => v.id == videoId)) return;

    final updated = current
        .map((v) => v.id == videoId ? update(v) : v)
        .toList();
    emit(loaded.copyWith(videos: updated));
  }

  /// videoIds already reported as viewed during this session. Scrolling back
  /// to a video, or the card being rebuilt when the PageView recycles it,
  /// must not report the same view twice. This is intentionally *not*
  /// persisted — it only dedupes within a session, so the server still needs
  /// its own per-user dedupe window to be the source of truth.
  final Set<int> _viewsReported = {};

  /// Fire-and-forget: a failed view report is not worth surfacing to the
  /// user or retrying, and must never interrupt playback. On failure the id
  /// is released so a later genuine view of the same video can try again.
  Future<void> recordView(int videoId) async {
    if (!_viewsReported.add(videoId)) return;

    try {
      await _repository.recordView(videoId);
    } catch (e, st) {
      _viewsReported.remove(videoId);
      _logError('Failed to record view for $videoId: $e', st);
    }
  }

  Future<List<Comment>> getComments(int videoId) async {
    try {
      return await _repository.getComments(videoId);
    } catch (e, st) {
      _logError(e.toString(), st);
      rethrow;
    }
  }

  /// Optimistically bumps comment count for [videoId], rolls back on error.
  Future<Comment> addComment(int videoId, String content) async {
    final previousCount = _commentCountOf(videoId);
    if (previousCount != null) {
      _updateVideo(videoId, (v) => v.copyWith(comments: previousCount + 1));
    }

    try {
      return await _repository.addComment(
        videoId: videoId,
        comment: content,
      );
    } catch (e, st) {
      _logError(e.toString(), st);
      if (previousCount != null) {
        _updateVideo(videoId, (v) => v.copyWith(comments: previousCount));
      }
      rethrow;
    }
  }

  /// Keeps the feed's comment badge in sync with the real total once the
  /// comments sheet has actually fetched it from the server (the optimistic
  /// bump in [addComment] only ever accounts for the viewer's own comment).
  void setCommentCount(int videoId, int count) {
    _updateVideo(videoId, (v) => v.copyWith(comments: count));
  }

  int? _commentCountOf(int videoId) {
    if (state is! VideoLoaded) return null;
    final matches =
        (state as VideoLoaded).videos.where((v) => v.id == videoId);
    if (matches.isEmpty) return null;
    return matches.first.engagementOverview?.comments ?? 0;
  }
}
