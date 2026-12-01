import 'dart:async';
import 'dart:typed_data';

import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/features/profile/data/models/video_model.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/my_video_full_screen_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

/// Grid cell for a video in "My videos". Renders a lightweight thumbnail
/// only — no [VideoPlayerController] is created here, since previously each
/// grid cell owned its own network video controller with no `dispose()`,
/// leaking a decoder per item until the app crashed on any non-trivial list.
class MyVideosItem extends StatelessWidget {
  const MyVideosItem({
    super.key,
    required this.video,
  });

  final VideoModel video;

  String? get _thumbnailUrl => _absoluteMediaUrl(video.thumbnailUrl);

  String? get _videoUrl => _absoluteMediaUrl(video.videoUrl);

  @override
  Widget build(BuildContext context) {
    final thumbnailUrl = _thumbnailUrl;
    final videoUrl = _videoUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Material(
        color: Colors.black,
        child: InkWell(
          onTap: () => _openPlayer(context, videoUrl),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _ProfileVideoThumbnail(
                thumbnailUrl: thumbnailUrl,
                videoUrl: videoUrl,
              ),
              const Center(
                child: Icon(
                  Icons.play_circle_fill,
                  color: Colors.white70,
                  size: 32,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _LikesBadge(count: video.likesCount ?? 0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPlayer(BuildContext context, String? videoUrl) {
    if (videoUrl == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'my_video'),
        builder: (_) => MyVideoFullScreenView(
          videoUrl: videoUrl,
          likesCount: video.likesCount ?? 0,
        ),
      ),
    );
  }
}

class _LikesBadge extends StatelessWidget {
  const _LikesBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.6),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 16, 6, 6),
        child: Row(
          children: [
            SvgPicture.asset(AppImages.likeOnIcon, width: 14, height: 14),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1,
                shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String? _absoluteMediaUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return '${ApiEndpoints.baseUrl}/$path';
}

/// Backend thumbnail when present. Falls back to a frame taken from the
/// video file when the URL is missing or the image fails to load.
class _ProfileVideoThumbnail extends StatelessWidget {
  const _ProfileVideoThumbnail({
    required this.thumbnailUrl,
    required this.videoUrl,
  });

  final String? thumbnailUrl;
  final String? videoUrl;

  @override
  Widget build(BuildContext context) {
    final url = thumbnailUrl;
    if (url == null) {
      return _VideoFrameThumbnail(videoUrl: videoUrl);
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          _VideoFrameThumbnail(videoUrl: videoUrl),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _ThumbnailPlaceholder(loading: true);
      },
    );
  }
}

class _VideoFrameThumbnail extends StatefulWidget {
  const _VideoFrameThumbnail({required this.videoUrl});

  final String? videoUrl;

  @override
  State<_VideoFrameThumbnail> createState() => _VideoFrameThumbnailState();
}

class _VideoFrameThumbnailState extends State<_VideoFrameThumbnail> {
  static const int _maxConcurrent = 2;
  static int _active = 0;
  static final List<Completer<void>> _waiters = [];

  static final Map<String, Uint8List> _memoryCache = {};
  static final Set<String> _failedUrls = {};

  Uint8List? _bytes;
  bool _failed = false;
  bool _cancelled = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _applyCachedOrStart(notify: false);
  }

  @override
  void didUpdateWidget(covariant _VideoFrameThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl == widget.videoUrl) return;
    _applyCachedOrStart(notify: true);
  }

  @override
  void dispose() {
    _cancelled = true;
    _requestId++;
    super.dispose();
  }

  void _applyCachedOrStart({required bool notify}) {
    final url = widget.videoUrl;
    final cached = url == null ? null : _memoryCache[url];
    final failed = cached == null && (url == null || _failedUrls.contains(url));

    void assign() {
      _bytes = cached;
      _failed = failed;
    }

    if (cached != null || failed) {
      _requestId++;
      if (notify) {
        setState(assign);
      } else {
        assign();
      }
      return;
    }

    if (notify) {
      setState(() {
        _bytes = null;
        _failed = false;
      });
    }
    _load();
  }

  Future<void> _load() async {
    final url = widget.videoUrl;
    if (url == null) return;

    final requestId = ++_requestId;
    var acquired = false;
    try {
      await _acquire();
      acquired = true;
      if (_cancelled || requestId != _requestId) return;

      final cachedAfterWait = _memoryCache[url];
      if (cachedAfterWait != null) {
        if (mounted) setState(() => _bytes = cachedAfterWait);
        return;
      }
      if (_failedUrls.contains(url)) {
        if (mounted) setState(() => _failed = true);
        return;
      }

      final bytes = await VideoThumbnail.thumbnailData(
        video: url,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 400,
        quality: 60,
        timeMs: 500,
      );
      if (_cancelled || requestId != _requestId) {
        if (bytes != null && bytes.isNotEmpty) _memoryCache[url] = bytes;
        return;
      }
      if (bytes == null || bytes.isEmpty) {
        _failedUrls.add(url);
        if (mounted) setState(() => _failed = true);
      } else {
        _memoryCache[url] = bytes;
        if (mounted) setState(() => _bytes = bytes);
      }
    } catch (_) {
      if (_cancelled || requestId != _requestId) return;
      _failedUrls.add(url);
      if (mounted) setState(() => _failed = true);
    } finally {
      if (acquired) _release();
    }
  }

  static Future<void> _acquire() async {
    if (_active < _maxConcurrent) {
      _active++;
      return;
    }
    final waiter = Completer<void>();
    _waiters.add(waiter);
    await waiter.future;
  }

  static void _release() {
    if (_waiters.isNotEmpty) {
      _waiters.removeAt(0).complete();
      return;
    }
    if (_active > 0) _active--;
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes != null) {
      return Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
    }
    return _ThumbnailPlaceholder(loading: !_failed && widget.videoUrl != null);
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder({this.loading = false});

  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade800,
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white70,
              ),
            )
          : const Icon(
              Icons.videocam_outlined,
              color: Colors.white38,
              size: 28,
            ),
    );
  }
}
