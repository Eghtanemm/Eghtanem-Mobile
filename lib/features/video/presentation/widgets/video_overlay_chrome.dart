import 'package:egtanem_application/core/constants/app_dimensions.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/home/presentation/widgets/icon_text_button.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_playback_prefs.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_seek_bar.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_status_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

/// Everything drawn on top of the video: the progress bar, the caption, the
/// like/comment/share/mute/settings column and the transient pills.
///
/// It is one widget so the fade applies to all of it at once, and so the
/// whole overlay can be rendered and screenshotted on its own.
class VideoOverlayChrome extends StatelessWidget {
  const VideoOverlayChrome({
    super.key,
    required this.video,
    required this.controller,
    required this.opacity,
    this.ignoring = false,
    required this.isMuted,
    required this.onLikePressed,
    required this.onCommentsPressed,
    required this.onSharePressed,
    required this.onMuteToggled,
    required this.onSettingsPressed,
    this.resumedFrom,
    this.onResumeRestart,
    this.onResumeDismiss,
    this.showDataSaverHint = false,
    this.onEnableDataSaver,
    this.onDismissDataSaverHint,
    this.onScrubStart,
    this.onScrubEnd,
  });

  static const Key chromeKey = ValueKey('video_overlay_chrome');

  final Video video;
  final VideoPlayerController controller;
  final double opacity;
  final bool ignoring;
  final bool isMuted;
  final VoidCallback onLikePressed;
  final VoidCallback onCommentsPressed;
  final VoidCallback onSharePressed;
  final VoidCallback onMuteToggled;
  final VoidCallback onSettingsPressed;
  final Duration? resumedFrom;
  final VoidCallback? onResumeRestart;
  final VoidCallback? onResumeDismiss;
  final bool showDataSaverHint;
  final VoidCallback? onEnableDataSaver;
  final VoidCallback? onDismissDataSaverHint;
  final VoidCallback? onScrubStart;
  final VoidCallback? onScrubEnd;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: ignoring,
      child: AnimatedOpacity(
        key: chromeKey,
        opacity: opacity,
        duration: const Duration(milliseconds: 200),
        child: Stack(
          children: [
            Positioned(
              left: 16.w,
              right: 16.w,
              bottom: AppDimensions.contentAboveNavBar(16.h),
              child: VideoSeekBar(
                controller: controller,
                onScrubStart: onScrubStart,
                onScrubEnd: onScrubEnd,
              ),
            ),
            // Caption stays hidden, exactly as it was before this work (the
            // card had it commented out). Re-enable by adding a VideoCaption
            // here; it already follows the same fade as the rest of the chrome.
            // Positioned(
            //   left: 16.w,
            //   right: 16.w,
            //   bottom: AppDimensions.contentAboveNavBar(40.h),
            //   child: VideoCaption(video: video),
            // ),
            Positioned(
              left: 16.w,
              bottom: AppDimensions.contentAboveNavBar(90.h),
              child: VideoInteractionPanel(
                video: video,
                isMuted: isMuted,
                onLikePressed: onLikePressed,
                onCommentsPressed: onCommentsPressed,
                onSharePressed: onSharePressed,
                onMuteToggled: onMuteToggled,
                onSettingsPressed: onSettingsPressed,
              ),
            ),
            if (resumedFrom != null && onResumeRestart != null)
              Positioned(
                top: 96.h,
                left: 16.w,
                right: 16.w,
                child: Center(
                  child: VideoResumeChip(
                    position: resumedFrom!,
                    onRestart: onResumeRestart!,
                    onDismiss: onResumeDismiss ?? onResumeRestart!,
                  ),
                ),
              ),
            if (showDataSaverHint && onEnableDataSaver != null)
              Positioned(
                top: resumedFrom != null ? 140.h : 96.h,
                left: 16.w,
                right: 16.w,
                child: Center(
                  child: VideoDataSaverHint(
                    onEnable: onEnableDataSaver!,
                    onDismiss: onDismissDataSaverHint ?? onEnableDataSaver!,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The like / comment / share / mute / settings column.
class VideoInteractionPanel extends StatelessWidget {
  const VideoInteractionPanel({
    super.key,
    required this.video,
    required this.isMuted,
    required this.onLikePressed,
    required this.onCommentsPressed,
    required this.onSharePressed,
    required this.onMuteToggled,
    required this.onSettingsPressed,
  });

  static const Key panelKey = ValueKey('video_interaction_panel');
  static const Key likeKey = ValueKey('video_like_button');

  final Video video;
  final bool isMuted;
  final VoidCallback onLikePressed;
  final VoidCallback onCommentsPressed;
  final VoidCallback onSharePressed;
  final VoidCallback onMuteToggled;
  final VoidCallback onSettingsPressed;

  @override
  Widget build(BuildContext context) {
    final liked = video.isLikedByViewer == true;

    return Column(
      key: panelKey,
      children: [
        _InteractionButton(
          key: likeKey,
          icon: liked ? AppImages.likeOnIcon : AppImages.likeOffIcon,
          label: _formatCount(video.engagementOverview?.likes ?? 0),
          onPressed: onLikePressed,
          iconColor: liked ? Theme.of(context).colorScheme.primary : null,
          labelColor: liked ? Theme.of(context).colorScheme.primary : null,
        ),
        SizedBox(height: 16.h),
        _InteractionButton(
          icon: AppImages.comment,
          label: _formatCount(video.engagementOverview?.comments ?? 0),
          onPressed: onCommentsPressed,
        ),
        SizedBox(height: 16.h),
        _InteractionButton(
          icon: AppImages.share,
          label: 'مشاركة',
          onPressed: onSharePressed,
        ),
        SizedBox(height: 16.h),
        IconButton(
          icon: Icon(
            isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            color: Colors.white,
            size: 28.sp,
          ),
          onPressed: onMuteToggled,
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
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatCount(int number) {
    if (number >= 1e6) return '${(number / 1e6).toStringAsFixed(1)}M';
    if (number >= 1e3) return '${(number / 1e3).toStringAsFixed(1)}k';
    return number.toString();
  }
}

class _InteractionButton extends StatelessWidget {
  const _InteractionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconColor,
    this.labelColor,
  });

  final String icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    return IconTextButton(
      iconPath: icon,
      label: label,
      onTap: onPressed,
      iconColor: iconColor,
      labelColor: labelColor,
    );
  }
}

/// Title and description for the video.
///
/// Not rendered by [VideoOverlayChrome] yet: the feed keeps the caption hidden,
/// as it was before the fade work. Kept here, wired to the same fade, so
/// turning it back on is a one-line change.
class VideoCaption extends StatelessWidget {
  const VideoCaption({super.key, required this.video});

  static const Key captionKey = ValueKey('video_caption');

  final Video video;

  @override
  Widget build(BuildContext context) {
    final title = video.title?.trim() ?? '';
    final description = video.description?.trim() ?? '';
    if (title.isEmpty && description.isEmpty) return const SizedBox.shrink();

    final shadow = Shadow(
      color: Colors.black.withValues(alpha: 0.8),
      blurRadius: 4,
      offset: const Offset(0, 1),
    );

    return Column(
      key: captionKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 4.h),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.white14s400w(context).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                shadows: [shadow],
              ),
            ),
          ),
        if (description.isNotEmpty)
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.white12s400w(context).copyWith(
              color: Colors.white,
              height: 1.4,
              shadows: [shadow],
            ),
          ),
      ],
    );
  }
}

/// Video settings: playback speed, data saver and starting over.
///
/// The sheet only reports what the viewer picked; the card persists it.
class VideoSettingsSheet extends StatelessWidget {
  const VideoSettingsSheet({
    super.key,
    required this.playbackSpeed,
    required this.dataSaver,
    required this.onSpeedSelected,
    required this.onDataSaverChanged,
    required this.onRestart,
  });

  static const Key dataSaverSwitchKey = ValueKey('video_data_saver_switch');
  static const Key restartKey = ValueKey('video_restart_button');

  final double playbackSpeed;
  final bool dataSaver;
  final ValueChanged<double> onSpeedSelected;
  final ValueChanged<bool> onDataSaverChanged;
  final VoidCallback onRestart;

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
            children: VideoPlaybackPrefs.speedOptions.map((speed) {
              final isSelected = playbackSpeed == speed;
              return ChoiceChip(
                label: Text(
                  _speedLabel(speed),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                ),
                selected: isSelected,
                selectedColor: Theme.of(context).colorScheme.primary,
                onSelected: (selected) {
                  if (selected) onSpeedSelected(speed);
                },
              );
            }).toList(),
          ),
          SizedBox(height: 12.h),
          SwitchListTile(
            key: dataSaverSwitchKey,
            contentPadding: EdgeInsets.zero,
            value: dataSaver,
            onChanged: onDataSaverChanged,
            title: Text(
              'توفير البيانات',
              style: AppTextStyles.white16s4w(context),
            ),
            subtitle: Text(
              'يوقف تحميل الفيديوهات القادمة مقدمًا على الشبكة الضعيفة',
              style: AppTextStyles.white12s400w(context)
                  .copyWith(color: Colors.white70),
            ),
          ),
          SizedBox(height: 4.h),
          TextButton.icon(
            key: restartKey,
            onPressed: onRestart,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('من الأول'),
          ),
        ],
      ),
    );
  }

  String _speedLabel(double speed) {
    final text = speed == speed.roundToDouble()
        ? speed.toStringAsFixed(0)
        : speed.toString();
    return '${text}x';
  }
}
