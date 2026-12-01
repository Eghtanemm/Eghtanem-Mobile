import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/widgets/custom_loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:video_player/video_player.dart';

/// Full-screen playback for a single "My videos" item, opened on tap.
/// Only one [VideoPlayerController] ever exists for this flow, and it is
/// always disposed when the page closes.
class MyVideoFullScreenView extends StatefulWidget {
  const MyVideoFullScreenView({
    super.key,
    required this.videoUrl,
    this.likesCount = 0,
  });

  final String videoUrl;
  final int likesCount;

  @override
  State<MyVideoFullScreenView> createState() => _MyVideoFullScreenViewState();
}

class _MyVideoFullScreenViewState extends State<MyVideoFullScreenView> {
  VideoPlayerController? _controller;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    try {
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() => _controller = controller);
      controller
        ..setLooping(true)
        ..play();
    } catch (_) {
      controller.dispose();
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void dispose() {
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final controller = _controller;
    if (controller == null) return;
    setState(() {
      controller.value.isPlaying ? controller.pause() : controller.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(child: _buildBody()),
          Positioned(
            top: 8,
            right: 8,
            child: SafeArea(
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: SafeArea(
              child: _FullscreenLikesBadge(count: widget.likesCount),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.white54, size: 48),
          const SizedBox(height: 12),
          const Text(
            'تعذّر تشغيل الفيديو',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      );
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const CustomLoadingIndicator();
    }

    return GestureDetector(
      onTap: _togglePlay,
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio,
        child: VideoPlayer(controller),
      ),
    );
  }
}

class _FullscreenLikesBadge extends StatelessWidget {
  const _FullscreenLikesBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(AppImages.likeOnIcon, width: 18, height: 18),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
