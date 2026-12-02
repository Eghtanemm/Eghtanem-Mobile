import 'dart:async';

import 'package:egtanem_application/core/utilities/cache_manager.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:video_player/video_player.dart';

/// Warms up the feed so a swipe starts playback right away.
///
/// - Downloads the next [prefetchCount] videos in the background, one at a
///   time, into the disk cache (the files are small). Files bigger than
///   [maxFileBytes] are skipped and streamed normally, so mobile data stays
///   bounded.
/// - Also caches the video on screen (after the upcoming ones), so scrolling
///   back opens it from disk. The cache keeps the last 50 videos for 3 days
///   (see [customVideoCacheManager]).
/// - Keeps the next [readyCount] players already initialized from the cached
///   file. A card takes one with [take] and disposes it itself.
/// - Remembers videos that failed to load so they are skipped.
class VideoPreloader {
  VideoPreloader._();

  static final VideoPreloader instance = VideoPreloader._();

  static const int prefetchCount = 4;
  static const int readyCount = 2;
  static const int maxFileBytes = 25 * 1024 * 1024;
  static const Duration downloadTimeout = Duration(seconds: 60);

  final Map<int, Future<VideoPlayerController?>> _ready = {};
  final Set<int> _broken = {};
  final Set<int> _tooBig = {};
  int _generation = 0;
  String _signature = '';

  bool isBroken(int id) => _broken.contains(id);

  void markBroken(int id) => _broken.add(id);

  /// Returns the pre-initialized controller for [id], waiting for it if it is
  /// still loading, or null if there is none. The caller owns it afterwards.
  Future<VideoPlayerController?> take(int id) async {
    final future = _ready.remove(id);
    if (future == null) return null;
    return future;
  }

  /// Call whenever the visible card changes or starts playing.
  void preload(List<Video> videos, int currentIndex) {
    final ahead = <int>[];
    for (var i = currentIndex + 1;
        i <= currentIndex + prefetchCount && i < videos.length;
        i++) {
      final id = videos[i].id;
      if (id != null && !_broken.contains(id)) ahead.add(id);
    }
    final current =
        currentIndex < videos.length ? videos[currentIndex].id : null;

    final signature = '${ahead.join(',')}|$current';
    if (signature == _signature) return;
    _signature = signature;
    final generation = ++_generation;

    final keep = ahead.take(readyCount).toSet();
    for (final id in _ready.keys.toList()) {
      if (!keep.contains(id)) {
        _ready.remove(id)!.then((c) => c?.dispose(), onError: (_) {});
      }
    }

    unawaited(_run(generation, ahead, current));
  }

  void clear() {
    _generation++;
    _signature = '';
    for (final f in _ready.values) {
      f.then((c) => c?.dispose(), onError: (_) {});
    }
    _ready.clear();
  }

  Future<void> _run(int generation, List<int> ahead, int? current) async {
    for (var i = 0; i < ahead.length; i++) {
      if (generation != _generation) return;
      final id = ahead[i];
      final cached = await _ensureCached(id);
      if (generation != _generation) return;
      if (cached != null && i < readyCount && !_ready.containsKey(id)) {
        _ready[id] = _initFromFile(cached);
      }
    }
    if (generation != _generation) return;
    if (current != null && !_broken.contains(current)) {
      await _ensureCached(current);
    }
  }

  Future<VideoPlayerController?> _initFromFile(FileInfo info) async {
    final controller = VideoPlayerController.file(info.file);
    try {
      await controller.initialize().timeout(const Duration(seconds: 10));
      await controller.setVolume(0);
      await controller.setLooping(true);
      return controller;
    } catch (_) {
      await controller.dispose();
      return null;
    }
  }

  /// Returns the cached file, downloading it if needed. Null when it could
  /// not be cached (too big, broken or offline).
  Future<FileInfo?> _ensureCached(int id) async {
    final key = id.toString();
    try {
      final existing = await customVideoCacheManager.getFileFromCache(key);
      if (existing != null) return existing;
      if (_broken.contains(id) || _tooBig.contains(id)) return null;

      FileInfo? result;
      final stream = customVideoCacheManager
          .getFileStream(key, withProgress: true)
          .timeout(downloadTimeout);
      await for (final response in stream) {
        if (response is DownloadProgress) {
          final total = response.totalSize;
          if (total != null && total > maxFileBytes) {
            _tooBig.add(id);
            return null;
          }
        } else if (response is FileInfo) {
          result = response;
        }
      }
      return result;
    } catch (_) {
      // A 4xx/5xx from the server (like a broken video) lands here.
      _broken.add(id);
      return null;
    }
  }
}
