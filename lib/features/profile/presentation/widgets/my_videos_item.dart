import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/features/profile/data/models/video_model.dart';
import 'package:egtanem_application/features/profile/presentation/widgets/my_video_full_screen_view.dart';
import 'package:flutter/material.dart';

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

  String? get _thumbnailUrl {
    final path = video.thumbnailUrl;
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return '${ApiEndpoints.baseUrl}/$path';
  }

  @override
  Widget build(BuildContext context) {
    final thumbnailUrl = _thumbnailUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Material(
        color: Colors.black,
        child: InkWell(
          onTap: () => _openPlayer(context),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (thumbnailUrl != null)
                Image.network(
                  thumbnailUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const _ThumbnailPlaceholder(),
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const _ThumbnailPlaceholder(loading: true);
                  },
                )
              else
                const _ThumbnailPlaceholder(),
              const Center(
                child: Icon(
                  Icons.play_circle_fill,
                  color: Colors.white70,
                  size: 32,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPlayer(BuildContext context) {
    final videoUrl = video.videoUrl;
    if (videoUrl == null || videoUrl.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MyVideoFullScreenView(
          videoUrl: videoUrl.startsWith('http')
              ? videoUrl
              : '${ApiEndpoints.baseUrl}/$videoUrl',
        ),
      ),
    );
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
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
            )
          : const Icon(Icons.videocam_outlined, color: Colors.white38, size: 28),
    );
  }
}
