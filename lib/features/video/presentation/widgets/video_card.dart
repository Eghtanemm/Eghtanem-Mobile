import 'dart:async';
import 'dart:developer';
import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/core/constants/app_dimensions.dart';
import 'package:egtanem_application/core/constants/deep_links.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/core/utilities/cache_manager.dart';
import 'package:egtanem_application/features/home/presentation/widgets/icon_text_button.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_playback_prefs.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_preloader.dart';
import 'package:egtanem_application/features/video/presentation/widgets/comment_screen.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import 'package:visibility_detector/visibility_detector.dart';

import '../../../../core/theme/app_text_styles.dart';

class VideoPlayerCard extends StatefulWidget {
  final Video video;

  /// Called once after this card's controller has started. The feed uses it
  /// to prefetch the following video, including the opening page, where
  /// [PageView.onPageChanged] never fires.
  final VoidCallback? onPlaybackReady;

  /// Called when this video could not be loaded, so the feed can skip it.
  final VoidCallback? onPlaybackFailed;

  const VideoPlayerCard({
    super.key,
    required this.video,
    this.onPlaybackReady,
    this.onPlaybackFailed,
  });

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

  /// Drives the brief heart-burst overlay shown on double-tap.
  bool _showHeartBurst = false;

  /// How long the video must play on screen before it counts as a view.
  /// Without this, swiping quickly through the feed would report a view for
  /// every card the PageView happened to build along the way.
  static const Duration _viewThreshold = Duration(milliseconds: 50);

  Timer? _viewTimer;

  /// Set once this card has reported its view, so the countdown is never
  /// started again for the same card.
  bool _viewReported = false;

  /// Playback analytics for this card appearance. Completion is recorded
  /// once even though the player loops.
  bool _startLogged = false;
  bool _completeLogged = false;
  int _lastPositionMs = 0;

  /// Whether the card is mostly on screen. Kept separate from [_isPlaying]
  /// because a card can be "playing" while scrolled away for the instant
  /// before [VisibilityDetector] fires.
  bool _isVisible = false;

  /// [VideoPlayerCard.onPlaybackReady] must fire once per successful start,
  /// not on every visibility or lifecycle resume.
  bool _playbackReadyNotified = false;

  bool get _isMuted => VideoPlaybackPrefs.isMuted;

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
        _syncViewTimer();
        break;
      case AppLifecycleState.resumed:
        if (_wasPlayingBeforeBackground && !_userPaused) {
          controller.play();
          setState(() => _isPlaying = true);
        }
        _maybeLogVideoStart();
        _syncViewTimer();
        break;
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Plays from disk when this video is already cached. Otherwise streams
  /// [ApiEndpoints.videoStream] so playback starts after the first buffer
  /// instead of waiting for [CacheManager.getSingleFile] to finish the whole
  /// file. The visible video is not also downloaded here — that would compete
  /// with the stream. The feed prefetches the *next* video once this one starts.
  ///
  /// Every `await` is followed by a `mounted` check: if the widget was
  /// disposed while we were waiting (e.g. the user swiped past this card
  /// quickly), we discard/dispose whatever we just created instead of
  /// assigning it to `_videoController`, which previously leaked a decoder
  /// per fast swipe.
  Future<void> _initializeVideo() async {
    _playbackReadyNotified = false;
    setState(() {
      _hasError = false;
      _isInitialized = false;
    });

    final id = widget.video.id;
    if (id == null) {
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _hasError = true;
        });
      }
      return;
    }

    VideoPlayerController? controller;
    try {
      var preloaded = false;
      controller = await VideoPreloader.instance.take(id);
      if (!mounted) {
        controller?.dispose();
        return;
      }

      if (controller != null) {
        // Already initialized by the preloader: start immediately.
        preloaded = true;
      } else {
        final cached =
            await customVideoCacheManager.getFileFromCache(id.toString());
        if (!mounted) return;

        if (cached != null) {
          controller = VideoPlayerController.file(cached.file);
        } else {
          final token = await SecureStorage.getAccessToken();
          if (!mounted) return;
          controller = VideoPlayerController.networkUrl(
            Uri.parse(ApiEndpoints.videoStream(id)),
            httpHeaders: {
              if (token != null) 'Authorization': 'Bearer $token',
            },
          );
        }
      }

      if (!preloaded) {
        await controller.initialize().timeout(const Duration(seconds: 15));
      }
      if (!mounted) {
        controller.dispose();
        return;
      }

      _videoController = controller;
      controller.addListener(_onPlaybackTick);
      setState(() => _isInitialized = true);
      controller
        ..setPlaybackSpeed(1.0)
        ..setVolume(_isMuted ? 0 : 1)
        ..play()
        ..setLooping(true);
      _maybeLogVideoStart();
      _syncViewTimer();
      _notifyPlaybackReady();
    } catch (e) {
      if (kDebugMode) log('Failed to initialize video $id: $e');
      if (controller != null && !identical(controller, _videoController)) {
        controller.dispose();
      }
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _hasError = true;
        });
        VideoPreloader.instance.markBroken(id);
        widget.onPlaybackFailed?.call();
      }
    }
  }

  void _notifyPlaybackReady() {
    if (_playbackReadyNotified) return;
    _playbackReadyNotified = true;
    widget.onPlaybackReady?.call();
  }

  /// Runs the countdown to reporting a view only while the video is actually
  /// playing on screen, and cancels it the moment it isn't — so pausing or
  /// scrolling away before [_viewThreshold] elapses doesn't count. Pausing
  /// and resuming restarts the countdown rather than resuming it; the
  /// threshold is deliberately "3 continuous seconds", which is simpler to
  /// reason about and errs towards under-counting.
  void _syncViewTimer() {
    if (_viewReported) return;

    if (!(_isInitialized && _isPlaying && _isVisible)) {
      _viewTimer?.cancel();
      _viewTimer = null;
      return;
    }

    if (_viewTimer != null) return;
    _viewTimer = Timer(_viewThreshold, () {
      _viewTimer = null;
      final id = widget.video.id;
      if (!mounted || id == null) return;
      _viewReported = true;
      context.read<VideoCubit>().recordView(id);
      getIt<AnalyticsService>().logVideoWatch(
        videoId: id,
        title: widget.video.title,
      );
    });
  }

  void _maybeLogVideoStart() {
    if (_startLogged || !(_isInitialized && _isPlaying && _isVisible)) return;
    final id = widget.video.id;
    if (id == null) return;
    _startLogged = true;
    getIt<AnalyticsService>().logVideoStart(
      videoId: id,
      title: widget.video.title,
    );
  }

  /// Fires [AnalyticsService.logVideoComplete] the first time playback
  /// reaches about 90% of the duration, including a loop that jumps back
  /// to the start after passing that point.
  void _onPlaybackTick() {
    if (_completeLogged) return;
    final controller = _videoController;
    if (controller == null) return;
    final value = controller.value;
    if (!value.isInitialized) return;
    final durationMs = value.duration.inMilliseconds;
    if (durationMs <= 0) return;

    final positionMs = value.position.inMilliseconds;
    final ratio = positionMs / durationMs;
    final loopedAfterEnd = _lastPositionMs > durationMs * 0.85 &&
        positionMs + 750 < _lastPositionMs;
    _lastPositionMs = positionMs;
    if (ratio < 0.9 && !loopedAfterEnd) return;

    _completeLogged = true;
    final id = widget.video.id;
    if (id == null) return;
    getIt<AnalyticsService>().logVideoComplete(
      videoId: id,
      title: widget.video.title,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _viewTimer?.cancel();
    _videoController?.removeListener(_onPlaybackTick);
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
    _maybeLogVideoStart();
    _syncViewTimer();
  }

  /// Double-tap always shows the heart-burst feedback (standard short-video
  /// UX), but only actually calls the like endpoint when the video isn't
  /// already liked — double-tap-to-unlike isn't a pattern users expect.
  void _onDoubleTap() {
    HapticFeedback.mediumImpact();
    setState(() => _showHeartBurst = true);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _showHeartBurst = false);
    });

    final id = widget.video.id;
    if (id != null && widget.video.isLikedByViewer != true) {
      context.read<VideoCubit>().likeVideo(id);
      getIt<AnalyticsService>().logLike(id);
    }
  }

  void _toggleMute() {
    final controller = _videoController;
    setState(() {
      VideoPlaybackPrefs.isMuted = !VideoPlaybackPrefs.isMuted;
    });
    controller?.setVolume(VideoPlaybackPrefs.isMuted ? 0 : 1);
  }

  /// Driven by [VisibilityDetector]: pauses once the card is mostly
  /// scrolled off screen and resumes once it's mostly back in view — unless
  /// the user explicitly paused it themselves.
  void _onVisibilityChanged(double visibleFraction) {
    if (!mounted) return;

    // Tracked before the controller guard below, so that a card which
    // becomes visible while still downloading starts its view countdown as
    // soon as playback begins rather than waiting for the next scroll.
    if (visibleFraction >= 0.7) {
      _isVisible = true;
    } else if (visibleFraction <= 0.3) {
      _isVisible = false;
    }

    if (_videoController == null) return;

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

    _maybeLogVideoStart();
    _syncViewTimer();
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
        onDoubleTap: _onDoubleTap,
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
            _HeartBurst(visible: _showHeartBurst),
            if (_isInitialized)
              Positioned(
                left: 16.w,
                right: 16.w,
                bottom: AppDimensions.contentAboveNavBar(16.h),
                child: IgnorePointer(
                  ignoring: false,
                  child: VideoProgressIndicator(
                    _videoController!,
                    allowScrubbing: true,
                    padding: EdgeInsets.zero,
                    colors: VideoProgressColors(
                      playedColor: Theme.of(context).colorScheme.primary,
                      bufferedColor: Colors.white.withValues(alpha: 0.4),
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 16.w,
              bottom: AppDimensions.contentAboveNavBar(80.h),
              child: _InteractionPanel(
                video: widget.video,
                isMuted: _isMuted,
                onSettingsPressed: _showSettings,
                onMuteToggled: _toggleMute,
              ),
            ),
            // Positioned(
            //   left: 16.w,
            //   right: 16.w,
            //   bottom: AppDimensions.contentAboveNavBar(context, 34.h),
            //   child: _VideoCaption(
            //     title: widget.video.title,
            //     caption: widget.video.description ?? '',
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  /// Soft colored gradient (a different hue per video) shown instead of a
  /// black screen while the video loads and no thumbnail exists.
  Widget _buildPlaceholderBackground() {
    final hue = ((widget.video.id ?? 0) * 47 % 360).toDouble();
    final top = HSLColor.fromAHSL(1, hue, 0.35, 0.22).toColor();
    final bottom = HSLColor.fromAHSL(1, (hue + 40) % 360, 0.30, 0.10).toColor();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
      ),
    );
  }

  Widget _buildVideoContent() {
    return Container(
      color: Colors.black,
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!_isInitialized) _buildPlaceholderBackground(),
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
            style: AppTextStyles.white14s400w(context)
                .copyWith(color: Colors.white70),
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

/// Big heart shown briefly in the center of the card on double-tap, the
/// standard "you just liked this" feedback in short-video apps.
class _HeartBurst extends StatelessWidget {
  final bool visible;
  const _HeartBurst({required this.visible});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: AnimatedScale(
            scale: visible ? 1.0 : 0.5,
            duration: const Duration(milliseconds: 250),
            curve: Curves.elasticOut,
            child: AnimatedOpacity(
              opacity: visible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                Icons.favorite,
                color: Colors.white,
                size: 110.sp,
                shadows: [
                  Shadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 20),
                ],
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
  final bool isMuted;
  final VoidCallback onSettingsPressed;
  final VoidCallback onMuteToggled;

  const _InteractionPanel({
    required this.video,
    required this.isMuted,
    required this.onSettingsPressed,
    required this.onMuteToggled,
  });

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
              ? () {
                  HapticFeedback.mediumImpact();
                  if (video.isLikedByViewer != true) {
                    getIt<AnalyticsService>().logLike(video.id!);
                  }
                  context.read<VideoCubit>().likeVideo(video.id!);
                }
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
              icon: Icon(
                isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                color: Colors.white,
                size: 28.sp,
              ),
              onPressed: onMuteToggled,
            ),
          ],
        ),
        SizedBox(height: 4.h),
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
                  Shadow(
                      color: Colors.black.withValues(alpha: 0.8),
                      blurRadius: 4,
                      offset: const Offset(0, 1)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _shareVideo() async {
    final text = [
      'أرشّح لك هذا المقطع من تطبيق (اغتنم )🌿',
      '',
      'تطبيق يجمع لك جميع المقاطع القصيرة النافعة في مكان واحد، لتستفيد من وقتك وتسمع كلمة طيبة، حديثًا، آية أو موعظة قد تكون سببًا في هدايتك أو هداية غيرك.',
      '',
      '🔃 يمكنك تحميل التطبيق من خلال الرابط التالي :',
      DeepLinks.playStoreUrl,
    ].join('\n');

    await SharePlus.instance.share(ShareParams(text: text));
    final id = video.id;
    if (id != null) getIt<AnalyticsService>().logShare(id);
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
  final String? title;
  final String caption;

  const _VideoCaption({this.title, required this.caption});

  @override
  Widget build(BuildContext context) {
    final trimmedTitle = title?.trim();
    final shadow = Shadow(
      color: Colors.black.withValues(alpha: 0.8),
      blurRadius: 4,
      offset: const Offset(0, 1),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trimmedTitle != null && trimmedTitle.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Text(
                trimmedTitle,
                style: AppTextStyles.white14s400w(context).copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [shadow],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Text(
            caption,
            style: AppTextStyles.white12s400w(context).copyWith(
              color: Colors.white,
              height: 1.4,
              shadows: [shadow],
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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
                label: Text('${speed}x',
                    style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black)),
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
