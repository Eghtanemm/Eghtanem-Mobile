import 'dart:async';
import 'dart:developer';

import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/core/constants/deep_links.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/core/utilities/cache_manager.dart';
import 'package:egtanem_application/core/utilities/injection.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/features/video/presentation/cubit/video_cubit.dart';
import 'package:egtanem_application/features/video/presentation/utils/screen_awake.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_chrome_controller.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_playback_prefs.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_poster_cache.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_seek_math.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_preloader.dart';
import 'package:egtanem_application/features/video/presentation/widgets/comment_screen.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_gesture_layer.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_loading_overlay.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_overlay_chrome.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_status_chips.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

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
  /// How often the watched position is written while playing. Frequent enough
  /// that leaving the app abruptly doesn't lose much, rare enough to stay off
  /// the disk's critical path.
  static const Duration _positionSaveInterval = Duration(seconds: 5);

  /// Stalls in a row before the card offers the data saver.
  static const int _stallsBeforeDataSaverHint = 2;

  final VideoChromeController _chrome = VideoChromeController();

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

  /// Whether the app is in the foreground; part of the screen-awake decision.
  bool _isForeground = true;

  /// Whether this card currently holds the screen awake.
  bool _awakeHeld = false;

  /// True while the player is buffering mid-playback (the opening load has its
  /// own overlay).
  bool _isBuffering = false;

  /// Stalls seen since the card was built, and whether the data saver hint has
  /// already been offered for this card.
  int _stallCount = 0;
  bool _dataSaverHintShown = false;
  bool _showDataSaverHint = false;

  /// Where the video was resumed from, when it had a saved position.
  Duration? _resumedFrom;
  Timer? _resumeChipTimer;

  /// Poster frame for the loading state, when one could be generated.
  Uint8List? _posterBytes;

  /// Direction of the last double-tap seek, while its feedback is on screen.
  bool? _seekFeedbackForward;
  Timer? _seekFeedbackTimer;

  /// How long the video must play on screen before it counts as a view.
  /// Without this, swiping quickly through the feed would report a view for
  /// every card the PageView happened to build along the way.
  static const Duration _viewThreshold = Duration(milliseconds: 50);

  Timer? _viewTimer;
  Timer? _positionSaveTimer;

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
    _chrome.addListener(_onChromeChanged);
    _initializeVideo();
  }

  void _onChromeChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _videoController;

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _isForeground = false;
        _wasPlayingBeforeBackground = _isPlaying;
        if (controller != null && _isPlaying) {
          controller.pause();
          setState(() => _isPlaying = false);
          _chrome.setPlaying(false);
        }
        _syncScreenAwake();
        _savePosition();
        _syncViewTimer();
        break;
      case AppLifecycleState.resumed:
        _isForeground = true;
        if (controller != null && _wasPlayingBeforeBackground && !_userPaused) {
          controller.play();
          setState(() => _isPlaying = true);
          _chrome.setPlaying(true);
        }
        _syncScreenAwake();
        _maybeLogVideoStart();
        _syncViewTimer();
        break;
      case AppLifecycleState.detached:
        _isForeground = false;
        _syncScreenAwake();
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
      _posterBytes = null;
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
          _loadPoster(cached.file.path);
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

      await _applySavedPosition(controller);
      if (!mounted) return;

      setState(() => _isInitialized = true);
      controller
        ..setPlaybackSpeed(VideoPlaybackPrefs.playbackSpeed)
        ..setVolume(_isMuted ? 0 : 1)
        ..play()
        ..setLooping(true);
      _maybeLogVideoStart();
      _syncViewTimer();
      _syncScreenAwake();
      _startPositionSaving();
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

  /// Generates a poster from the cached file, off the critical path: the
  /// placeholder shows first and is swapped for the real frame when it's
  /// ready.
  void _loadPoster(String path) {
    VideoPosterCache.posterFor(path).then((bytes) {
      if (!mounted || bytes == null) return;
      setState(() => _posterBytes = bytes);
    });
  }

  /// Continues a video that was left part way through, and shows the chip that
  /// offers to start it over instead.
  Future<void> _applySavedPosition(VideoPlayerController controller) async {
    final id = widget.video.id;
    if (id == null) return;

    final saved = await VideoPlaybackPrefs.resumePosition(id);
    if (saved == null || !mounted) return;

    final duration = controller.value.duration;
    if (duration <= Duration.zero) return;
    if (saved >= duration - VideoPlaybackPrefs.endTolerance) {
      await VideoPlaybackPrefs.clearPosition(id);
      return;
    }

    await controller.seekTo(saved);
    if (!mounted) return;

    setState(() => _resumedFrom = saved);
    _resumeChipTimer?.cancel();
    _resumeChipTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _resumedFrom = null);
    });
  }

  Future<void> _restartFromBeginning() async {
    final controller = _videoController;
    final id = widget.video.id;

    _resumeChipTimer?.cancel();
    if (mounted) setState(() => _resumedFrom = null);
    if (id != null) await VideoPlaybackPrefs.clearPosition(id);
    if (controller != null && controller.value.isInitialized) {
      await controller.seekTo(Duration.zero);
    }
  }

  void _startPositionSaving() {
    _positionSaveTimer?.cancel();
    _positionSaveTimer =
        Timer.periodic(_positionSaveInterval, (_) => _savePosition());
  }

  /// Writes the current position so the video can be picked up later. A
  /// position near the end is treated as finished and cleared instead.
  Future<void> _savePosition() async {
    final controller = _videoController;
    final id = widget.video.id;
    if (controller == null || id == null) return;

    final value = controller.value;
    if (!value.isInitialized) return;
    await VideoPlaybackPrefs.savePosition(
      id,
      position: value.position,
      duration: value.duration,
    );
  }

  /// Keeps the screen on exactly while this card is the one playing: it is
  /// initialised, playing, mostly on screen and the app is in the foreground.
  /// Anything else (pause, swipe away, backgrounding, dispose) hands the
  /// request back so the phone can sleep normally.
  void _syncScreenAwake() {
    final shouldHold = _isInitialized &&
        _isPlaying &&
        _isVisible &&
        _isForeground &&
        !_hasError;

    if (shouldHold && !_awakeHeld) {
      _awakeHeld = true;
      ScreenAwake.acquire(this);
    } else if (!shouldHold && _awakeHeld) {
      _awakeHeld = false;
      ScreenAwake.release(this);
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
    // Remembered so the feed reopens on this video next time the app starts.
    VideoPlaybackPrefs.setLastVideoId(id);
    getIt<AnalyticsService>().logVideoStart(
      videoId: id,
      title: widget.video.title,
    );
  }

  /// Fires [AnalyticsService.logVideoComplete] the first time playback
  /// reaches about 90% of the duration, including a loop that jumps back
  /// to the start after passing that point. Also keeps [_isBuffering] in sync
  /// so the card can show the stall spinner.
  void _onPlaybackTick() {
    final controller = _videoController;
    if (controller == null) return;
    final value = controller.value;
    if (!value.isInitialized) return;

    if (value.isBuffering != _isBuffering) {
      final wasBuffering = _isBuffering;
      _isBuffering = value.isBuffering;
      if (mounted) setState(() {});
      if (!wasBuffering && value.isBuffering) _registerStall();
    }

    if (_completeLogged) return;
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

  /// Counts stalls and offers the data saver once a couple have happened. Only
  /// ever offered once per card, and never when the mode is already on.
  void _registerStall() {
    if (!mounted || !_isPlaying) return;
    _stallCount++;
    if (_stallCount < _stallsBeforeDataSaverHint) return;
    if (_dataSaverHintShown || VideoPlaybackPrefs.dataSaver) return;
    _dataSaverHintShown = true;
    setState(() => _showDataSaverHint = true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _savePosition();
    if (_awakeHeld) {
      _awakeHeld = false;
      ScreenAwake.release(this);
    }
    _chrome.removeListener(_onChromeChanged);
    _chrome.dispose();
    _viewTimer?.cancel();
    _positionSaveTimer?.cancel();
    _resumeChipTimer?.cancel();
    _seekFeedbackTimer?.cancel();
    _videoController?.removeListener(_onPlaybackTick);
    _videoController?.pause();
    _videoController?.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    if (!mounted) return;
    final next = !_isPlaying;
    setState(() {
      _isPlaying = next;
      _userPaused = !next;
    });
    next ? _videoController?.play() : _videoController?.pause();
    _chrome.setPlaying(next);
    if (!next) _savePosition();
    _maybeLogVideoStart();
    _syncViewTimer();
    _syncScreenAwake();
  }

  /// A tap brings the controls back if they have faded. Only when they are
  /// already up does it toggle playback, so revealing the controls never
  /// interrupts the video by accident.
  void _handleTap() {
    if (!_chrome.isFullyVisible) {
      _chrome.touch();
      return;
    }
    _togglePlayback();
  }

  void _handleLongPress() {
    HapticFeedback.mediumImpact();
    _chrome.toggleHidden();
  }

  /// Double tap: ten seconds back on the left half, ten seconds forward on the
  /// right half, without interrupting playback. (While zoomed in the gesture
  /// layer uses the double tap to reset the zoom instead.)
  void _handleDoubleTapAt(Offset localPosition) {
    final controller = _videoController;
    final width = context.size?.width ?? 0;
    final forward = width > 0 && localPosition.dx >= width / 2;

    _chrome.touch();

    if (controller == null || !controller.value.isInitialized) return;
    final value = controller.value;
    controller.seekTo(
      VideoSeekMath.doubleTapTarget(
        position: value.position,
        duration: value.duration,
        forward: forward,
      ),
    );

    setState(() => _seekFeedbackForward = forward);
    _seekFeedbackTimer?.cancel();
    _seekFeedbackTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _seekFeedbackForward = null);
    });
  }

  void _toggleMute() {
    final muted = !_isMuted;
    VideoPlaybackPrefs.setMuted(muted);
    _videoController?.setVolume(muted ? 0 : 1);
    setState(() {});
  }

  void _selectSpeed(double speed) {
    VideoPlaybackPrefs.setPlaybackSpeed(speed);
    _videoController?.setPlaybackSpeed(speed);
    setState(() {});
  }

  Future<void> _enableDataSaver() async {
    await VideoPlaybackPrefs.setDataSaver(true);
    if (mounted) setState(() => _showDataSaverHint = false);
  }

  void _likeVideo() {
    final id = widget.video.id;
    if (id == null) return;
    HapticFeedback.mediumImpact();
    if (widget.video.isLikedByViewer != true) {
      getIt<AnalyticsService>().logLike(id);
    }
    context.read<VideoCubit>().likeVideo(id);
  }

  void _showComments() {
    final id = widget.video.id;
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
          initialComments: widget.video.lastComment != null
              ? <Comment>[widget.video.lastComment!]
              : const <Comment>[],
        ),
      ),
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
    final id = widget.video.id;
    if (id != null) getIt<AnalyticsService>().logShare(id);
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => VideoSettingsSheet(
          playbackSpeed: VideoPlaybackPrefs.playbackSpeed,
          dataSaver: VideoPlaybackPrefs.dataSaver,
          onSpeedSelected: (speed) {
            _selectSpeed(speed);
            setSheetState(() {});
          },
          onDataSaverChanged: (enabled) {
            VideoPlaybackPrefs.setDataSaver(enabled);
            setSheetState(() {});
            if (mounted) setState(() {});
          },
          onRestart: () {
            _restartFromBeginning();
            Navigator.of(sheetContext).pop();
          },
        ),
      ),
    );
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

    if (_videoController == null) {
      _syncScreenAwake();
      return;
    }

    if (visibleFraction <= 0.3) {
      if (_isPlaying) {
        setState(() => _isPlaying = false);
        _videoController?.pause();
        _chrome.setPlaying(false);
      }
      _savePosition();
    } else if (visibleFraction >= 0.7) {
      if (!_isPlaying && !_userPaused) {
        setState(() => _isPlaying = true);
        _videoController?.play();
        _chrome.setPlaying(true);
      }
    }

    _syncScreenAwake();
    _maybeLogVideoStart();
    _syncViewTimer();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('video_${widget.video.id}'),
      onVisibilityChanged: (info) => _onVisibilityChanged(info.visibleFraction),
      child: Stack(
        children: [
          Positioned.fill(
            child: VideoGestureLayer(
              onTap: _handleTap,
              onDoubleTapAt: _handleDoubleTapAt,
              onLongPress: _handleLongPress,
              onTouch: _chrome.touch,
              child: _buildVideoContent(),
            ),
          ),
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
          if (_seekFeedbackForward != null)
            Positioned.fill(
              child: IgnorePointer(
                child: VideoSeekFeedback(forward: _seekFeedbackForward!),
              ),
            ),
          if (_isInitialized)
            Positioned.fill(
              child: VideoOverlayChrome(
                video: widget.video,
                controller: _videoController!,
                opacity: _chrome.opacity,
                ignoring: _chrome.state == VideoChromeState.hidden,
                isMuted: _isMuted,
                onLikePressed: _likeVideo,
                onCommentsPressed: _showComments,
                onSharePressed: _shareVideo,
                onMuteToggled: _toggleMute,
                onSettingsPressed: _showSettings,
                resumedFrom: _resumedFrom,
                onResumeRestart: _restartFromBeginning,
                onResumeDismiss: () => setState(() => _resumedFrom = null),
                showDataSaverHint: _showDataSaverHint,
                onEnableDataSaver: _enableDataSaver,
                onDismissDataSaverHint: () =>
                    setState(() => _showDataSaverHint = false),
                onScrubStart: _chrome.hold,
                onScrubEnd: _chrome.release,
              ),
            ),
        ],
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
          if (!_isInitialized)
            VideoPoster(
              thumbnailUrl: widget.video.thumbnailUrl,
              posterBytes: _posterBytes,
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
            const VideoLoadingOverlay(isBuffering: false),
          if (_isInitialized && _isBuffering)
            const VideoLoadingOverlay(isBuffering: true),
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
