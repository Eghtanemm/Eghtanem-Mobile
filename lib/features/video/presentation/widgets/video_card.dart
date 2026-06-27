import 'dart:ui';
import 'dart:developer';
import 'package:egtanem_application/core/constants/deep_links.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/theme/app_colors.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/core/utilities/cache_manger.dart';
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

class _VideoPlayerCardState extends State<VideoPlayerCard> {
  VideoPlayerController? _videoController;
  bool _isInitialized = false;
  bool _isPlaying = true;
  bool _isSpeedUp = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  // Update _initializeVideo method
  Future<void> _initializeVideo() async {
    try {
      log(widget.video.id.toString());
      final videoFile = await customVideoCacheManager
          .getSingleFile(widget.video.id.toString());

      _videoController = VideoPlayerController.file(videoFile);

      await _videoController?.initialize();

      if (mounted) {
        setState(() => _isInitialized = true);
        _videoController
          ?..play()
          ..setLooping(true);
      }
    } catch (e) {
      if (mounted) setState(() => _isInitialized = false);
    }
  }

  @override
  void dispose() {
    if (_isInitialized) {
      _videoController?.pause();
      _videoController?.dispose();
    }
    super.dispose();
  }

  // In _VideoPlayerCardState
  void _togglePlayback() {
    if (!mounted) return;
    setState(() => _isPlaying = !_isPlaying);
    _isPlaying ? _videoController?.play() : _videoController?.pause();
  }

  void _handleSpeedChange(bool speedUp) {
    _videoController?.setPlaybackSpeed(speedUp ? 2.0 : 1.0);
    if (mounted) {
      setState(() => _isSpeedUp = speedUp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('video_${widget.video.id}'),
      onVisibilityChanged: (info) {
        if (!mounted) return;
        if (info.visibleFraction == 0 && _isPlaying) {
          _togglePlayback();
        }
      },
      child: GestureDetector(
        onTap: _togglePlayback,
        onLongPressStart: (_) => _handleSpeedChange(true),
        onLongPressEnd: (_) => _handleSpeedChange(false),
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
            if (_isSpeedUp) const _SpeedIndicator(),
            _PlayButton(isPlaying: _isPlaying),
            _InteractionPanel(
              video: widget.video,
            ),
            _VideoCaption(caption: widget.video.description ?? ''),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoContent() {
    return Container(
      color: Colors.black,
      width: double.infinity,
      height: double.infinity,
      child: _isInitialized
          ? FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: _videoController!.value.size.width,
                height: _videoController!.value.size.height,
                child: VideoPlayer(_videoController!),
              ),
            )
          : const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
    );
  }
}

class _SpeedIndicator extends StatelessWidget {
  const _SpeedIndicator();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 40.h,
      left: 16.w,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.fast_forward_rounded, color: Colors.white, size: 16.sp),
                SizedBox(width: 4.w),
                Text('2x speed', style: AppTextStyles.white14s400w(context).copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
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

  const _InteractionPanel({required this.video});

  @override
  Widget build(BuildContext context) {
    final liked = video.isLikedByViewer == true;
    final canToggle = video.id != null;

    return Positioned(
      left: 16.w,
      bottom: 80.h,
      child: Column(
        children: [
          _InteractionButton(
            icon: AppImages.likeOffIcon,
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
        ],
      ),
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

  Uri _buildDeepLink() {
    return Uri(
      scheme: DeepLinks.customScheme,
      host: DeepLinks.customHost,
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
    return Positioned(
      left: 16.w,
      right: 16.w,
      bottom: 30.h,
      child: Directionality(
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
      ),
    );
  }
}
