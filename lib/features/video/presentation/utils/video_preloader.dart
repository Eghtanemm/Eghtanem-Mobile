import 'dart:async';

import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/core/utilities/cache_manager.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:video_player/video_player.dart';

/// Keeps the next few feed videos already initialized (first buffer loaded,
/// paused) so a swipe can start playback without a connect + buffer wait.
///
/// A card takes ownership of a controller with [take] and disposes it itself.
/// Controllers that are no longer in the window are disposed here.
class VideoPreloader {
  VideoPreloader._();

  static final VideoPreloader instance = VideoPreloader._();

  /// How many videos ahead of the visible one are kept ready.
  static const int ahead = 2;

  final Map<int, _Entry> _entries = {};

  /// Returns the pre-initialized controller for [id], waiting for it if it is
  /// still loading, or null if there is none. The caller owns it afterwards.
  Future<VideoPlayerController?> take(int id) async {
    final entry = _entries.remove(id);
    if (entry == null) return null;
    return entry.future;
  }

  /// Makes sure the [ahead] videos after [currentIndex] are loading, and
  /// disposes ready controllers outside that window.
  void preload(List<Video> videos, int currentIndex) {
    final wanted = <int>[];
    for (var i = currentIndex + 1;
        i <= currentIndex + ahead && i < videos.length;
        i++) {
      final id = videos[i].id;
      if (id != null) wanted.add(id);
    }

    for (final id in _entries.keys.toList()) {
      if (!wanted.contains(id)) _entries.remove(id)!.cancel();
    }

    Future<VideoPlayerController?>? previous;
    for (final id in wanted) {
      final existing = _entries[id];
      if (existing != null) {
        previous = existing.future;
        continue;
      }
      // Load one at a time so the second never competes with the first or
      // with the video on screen.
      final entry = _Entry(_create(id, after: previous));
      _entries[id] = entry;
      previous = entry.future;
    }
  }

  void clear() {
    for (final entry in _entries.values) {
      entry.cancel();
    }
    _entries.clear();
  }

  Future<VideoPlayerController?> _create(
    int id, {
    Future<VideoPlayerController?>? after,
  }) async {
    if (after != null) {
      try {
        await after;
      } catch (_) {}
    }
    VideoPlayerController? controller;
    try {
      final cached =
          await customVideoCacheManager.getFileFromCache(id.toString());
      if (cached != null) {
        controller = VideoPlayerController.file(cached.file);
      } else {
        final token = await SecureStorage.getAccessToken();
        controller = VideoPlayerController.networkUrl(
          Uri.parse(ApiEndpoints.videoStream(id)),
          httpHeaders: {
            if (token != null) 'Authorization': 'Bearer $token',
          },
        );
      }
      await controller.initialize();
      await controller.setVolume(0);
      await controller.setLooping(true);
      return controller;
    } catch (_) {
      await controller?.dispose();
      return null;
    }
  }
}

class _Entry {
  _Entry(this.future);

  final Future<VideoPlayerController?> future;

  /// Disposes the controller once it is ready (or immediately if it is).
  void cancel() {
    future.then((c) => c?.dispose(), onError: (_) {});
  }
}
