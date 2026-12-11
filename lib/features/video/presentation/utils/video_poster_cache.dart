import 'package:flutter/foundation.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

/// Grabs a single frame out of a video file that is already on disk, so the
/// feed can show a real poster instead of a black screen while the video
/// loads.
///
/// Only local files are used on purpose: generating a frame from the network
/// stream would download part of the video just for the poster, which is the
/// opposite of what the data saver mode is for. Anything that fails returns
/// null and the caller falls back to the server thumbnail or a placeholder.
class VideoPosterCache {
  VideoPosterCache._();

  static final Map<String, Uint8List?> _cache = <String, Uint8List?>{};

  static Future<Uint8List?> posterFor(String videoPath) async {
    if (_cache.containsKey(videoPath)) return _cache[videoPath];

    try {
      final bytes = await VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 480,
        quality: 60,
      );
      _cache[videoPath] = bytes;
      return bytes;
    } catch (error) {
      if (kDebugMode) debugPrint('Poster generation failed for $videoPath: $error');
      _cache[videoPath] = null;
      return null;
    }
  }

  @visibleForTesting
  static void resetForTest() => _cache.clear();
}
