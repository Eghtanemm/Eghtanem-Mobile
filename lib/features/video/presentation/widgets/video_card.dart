import 'dart:developer';
import 'package:egtanem_application/core/constants/app_dimensions.dart';
import 'package:egtanem_application/core/constants/deep_links.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/core/utilities/cache_manager.dart';
import 'package:egtanem_application/features/home/presentation/widgets/icon_text_button.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:egtanem_application/features/video/presentation/widgets/comment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import 'package:visibility_detector/visibility_detector.dart';

import '../../../../core/theme/app_text_styles.dart';

class VideoPlayerCard extends StatefulWidget {
  final Video video;

  const VideoPlayerCard({super.key, required this.video});

  @override
  State<VideoPlayerCard> createState() => _VideoPlayerCardState();
}

class _VideoPlayerCardState extends State<VideoPlayerCard>
    with WidgetsBindingObserver {
  VideoPlayerController? _videoController;
  bool _isInitialized = false;
  bool _isPlaying = true;
  bool _hasError = false;

  /// True only when the *user* explicitly paused via tap. Distinguishes an
  /// intentional pause from the automatic pause/resume driven by
  /// [VisibilityDetector] and app lifecycle changes, so we never resume a
  /// video the user chose to stop.
  bool _userPaused = false;

  /// Whether playback was active right before the app went to the
  /// background, so we know whether to resume it in [didChangeAppLifecycleState].
  bool _wasPlayingBeforeBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeVideo();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _videoController;
    if (controller == null) return;

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _wasPlayingBeforeBackground = _isPlaying;
        if (_isPlaying) {
          controller.pause();
          setState(() => _isPlaying = false);
        }
        break;
      case AppLifecycleState.resumed:
        if (_wasPlayingBeforeBackground && !_userPaused) {
          controller.play();
          setState(() => _isPlaying = true);
        }
        break;
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Downloads (or reads from cache) and initializes the video, then starts
  /// playback. Every `await` is followed by a `mounted` check: if the widget
  /// was disposed while we were waiting (e.g. the user swiped past this card
  /// quickly), we discard/dispose whatever we just created instead of
  /// assigning it to `_videoController`, which previously leaked a decoder
  /// per fast swipe.
  Future<void> _initializeVideo() async {
    setState(() {
      _hasError = false;
      _isInitialized = false;
    });

    try {
      final videoFile = await customVideoCacheManager
          .getSingleFile(widget.video.id.toString());
      if (!mounted) return;

      final controller = VideoPlayerController.file(videoFile);
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }

      _videoController = controller;
      setState(() => _isInitialized = true);
      controller
        ..setPlaybackSpeed(1.0)
        ..play()
        ..setLooping(true);
    } catch (e) {
      log('Failed to initialize video ${widget.video.id}: $e');
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _videoController?.pause();
    _videoController?.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    if (!mounted) return;
    setState(() {
      _isPlaying = !_isPlaying;
      _userPaused = !_isPlaying;
    });
    _isPlaying ? _videoController?.play() : _videoController?.pause();
  }

  /// Driven by [VisibilityDetector]: pauses once the card is mostly
  /// scrolled off screen and resumes once it's mostly back in view — unless
  /// the user explicitly paused it themselves.
  void _onVisibilityChanged(double visibleFraction) {
    if (!mounted || _videoController == null) return;

    if (visibleFraction <= 0.3) {
      if (_isPlaying) {
        setState(() => _isPlaying = false);
        _videoController?.pause();
      }
    } else if (visibleFraction >= 0.7) {
      if (!_isPlaying && !_userPaused) {
        setState(() => _isPlaying = true);
        _videoController?.play();
      }
    }
  }

  void _showSettings() {
    if (_videoController == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) => _VideoSettingsSheet(controller: _videoController!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('video_${widget.video.id}'),
      onVisibilityChanged: (info) => _onVisibilityChanged(info.visibleFraction),
      child: GestureDetector(
        onTap: _togglePlayback,
        child: Stack(
          children: [
            _buildVideoContent(),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 250.h,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _PlayButton(isPlaying: _isPlaying),
            Positioned(
              left: 16.w,
              bottom: _clearFloatingNavBar(context, 80.h),
              child: _InteractionPanel(
                video: widget.video,
                onSettingsPressed: _showSettings,
              ),
            ),
            Positioned(
              left: 16.w,
              right: 16.w,
              bottom: _clearFloatingNavBar(context, 30.h),
              child: _VideoCaption(caption: widget.video.description ?? ''),
            ),
          ],
        ),
      ),
    );
  }

  /// [base] plus enough clearance to sit above the floating bottom nav bar
  /// (and the device's own gesture-bar/home-indicator inset) — those
  /// bottom-anchored offsets previously ignored both, so the caption and
  /// action buttons ended up partially covered by the nav bar on most
  /// devices.
  double _clearFloatingNavBar(BuildContext context, double base) {
    final safeAreaBottom = MediaQuery.viewPaddingOf(context).bottom;
    return base + AppDimensions.navBarTotalHeight + safeAreaBottom;
  }

  Widget _buildVideoContent() {
    return Container(
      color: Colors.black,
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!_isInitialized && widget.video.thumbnailUrl != null)
            Image.network(
              widget.video.thumbnailUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          if (_isInitialized)
            FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: _videoController!.value.size.width,
                height: _videoController!.value.size.height,
                child: VideoPlayer(_videoController!),
              ),
            )
          else if (_hasError)
            _VideoErrorState(onRetry: _initializeVideo)
          else
            const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
        ],
      ),
    );
  }
}

class _VideoErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _VideoErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded, color: Colors.white70, size: 40.sp),
          SizedBox(height: 12.h),
          Text(
            'تعذّر تحميل الفيديو',
            style: AppTextStyles.white14s400w(context).copyWith(color: Colors.white70),
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: Text(
              'إعادة المحاولة',
              style: AppTextStyles.white14s400w(context).copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  final bool isPlaying;
  const _PlayButton({required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: isPlaying ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedScale(
            scale: isPlaying ? 1.5 : 1.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                size: 60.sp,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractionPanel extends StatelessWidget {
  final Video video;
  final VoidCallback onSettingsPressed;

  const _InteractionPanel({required this.video, required this.onSettingsPressed});

  @override
  Widget build(BuildContext context) {
    final liked = video.isLikedByViewer == true;
    final canToggle = video.id != null;

    return Column(
      children: [
          _InteractionButton(
            icon: liked ? AppImages.likeOnIcon : AppImages.likeOffIcon,
            count: video.engagementOverview?.likes ?? 0,
            onPressed: canToggle
                ? () => context.read<VideoCubit>().likeVideo(video.id!)
                : null,
            iconColor: liked ? Theme.of(context).colorScheme.primary : null,
            labelColor: liked ? Theme.of(context).colorScheme.primary : null,
          ),
          SizedBox(height: 16.h),
          _InteractionButton(
            icon: AppImages.comment,
            count: video.engagementOverview?.comments ?? 0,
            onPressed: () => _showComments(context),
          ),
          SizedBox(height: 16.h),
          _InteractionButton(
            icon: AppImages.share,
            label: 'مشاركة',
            onPressed: () => _shareVideo(),
          ),
          SizedBox(height: 16.h),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.more_vert, color: Colors.white, size: 30.sp),
                onPressed: onSettingsPressed,
              ),
              Text(
                'إعدادات',
                style: AppTextStyles.white12s400w(context).copyWith(
                  shadows: [
                    Shadow(color: Colors.black.withValues(alpha: 0.8), blurRadius: 4, offset: const Offset(0, 1)),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _shareVideo() async {
    final title = _clean(video.title) ?? 'فيديو من إغتنم';
    final description = _clean(video.description);
    final deepLink = _buildDeepLink();

    final text = [
      'أرشح لك هذا المقطع من تطبيق إغتنم',
      '',
      'العنوان: $title',
      if (description != null && description != title) description,
      '',
      'افتح المقطع من هنا:',
      deepLink,
    ].join('\n');

    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: title,
      ),
    );
  }

  /// Uses the verified https App Link (not the custom `egtanem://` scheme)
  /// so the shared link is actually clickable inside WhatsApp, Telegram,
  /// and other apps that strip or ignore custom URI schemes.
  Uri _buildDeepLink() {
    return Uri(
      scheme: DeepLinks.scheme,
      host: DeepLinks.host,
      path: video.id == null
          ? Routes.navigationBarView
          : '${Routes.watchVideo}/${video.id}',
    );
  }

  String? _clean(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  void _showComments(BuildContext context) {
    final id = video.id;
    if (id == null) return;

    final cubit = context.read<VideoCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: CommentsScreen(
          videoId: id,
          initialComments: video.lastComment != null
              ? <Comment>[video.lastComment!]
              : const <Comment>[],
        ),
      ),
    );
  }
}

class _InteractionButton extends StatelessWidget {
  final String icon;
  final String? label;
  final int? count;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? labelColor;

  const _InteractionButton({
    required this.icon,
    this.label,
    this.count,
    this.onPressed,
    this.iconColor,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return IconTextButton(
      iconPath: icon,
      label: label ?? _formatCount(count ?? 0),
      onTap: onPressed,
      iconColor: iconColor,
      labelColor: labelColor,
    );
  }

  String _formatCount(int number) {
    if (number >= 1e6) return '${(number / 1e6).toStringAsFixed(1)}M';
    if (number >= 1e3) return '${(number / 1e3).toStringAsFixed(1)}k';
    return number.toString();
  }
}

class _VideoCaption extends StatelessWidget {
  final String caption;

  const _VideoCaption({required this.caption});

  @override
  Widget build(BuildContext context) {
    return Directionality(
        textDirection: TextDirection.rtl,
        child: Text(
          caption,
          style: AppTextStyles.white12s400w(context).copyWith(
            color: Colors.white,
            height: 1.4,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.8),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
    );
  }
}

class _VideoSettingsSheet extends StatefulWidget {
  final VideoPlayerController controller;
  const _VideoSettingsSheet({required this.controller});

  @override
  State<_VideoSettingsSheet> createState() => _VideoSettingsSheetState();
}

class _VideoSettingsSheetState extends State<_VideoSettingsSheet> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('إعدادات الفيديو', style: AppTextStyles.white18sbold(context)),
          SizedBox(height: 20.h),
          Text('سرعة التشغيل', style: AppTextStyles.white16s4w(context)),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 10.w,
            children: [0.5, 1.0, 1.25, 1.5, 2.0].map((speed) {
              final isSelected = widget.controller.value.playbackSpeed == speed;
              return ChoiceChip(
                label: Text('${speed}x', style: TextStyle(color: isSelected ? Colors.white : Colors.black)),
                selected: isSelected,
                selectedColor: Theme.of(context).colorScheme.primary,
                onSelected: (selected) {
                  if (selected) {
                    widget.controller.setPlaybackSpeed(speed);
                    setState(() {});
                  }
                },
              );
            }).toList(),
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
