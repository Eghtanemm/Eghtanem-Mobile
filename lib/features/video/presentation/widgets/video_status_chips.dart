import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/features/video/presentation/utils/video_seek_math.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Pill offering to continue a video from where it was left, or to start it
/// over.
class VideoResumeChip extends StatelessWidget {
  const VideoResumeChip({
    super.key,
    required this.position,
    required this.onRestart,
    required this.onDismiss,
  });

  static const Key chipKey = ValueKey('video_resume_chip');
  static const Key restartKey = ValueKey('video_resume_restart');

  final Duration position;
  final VoidCallback onRestart;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: chipKey,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.play_circle_outline, color: Colors.white, size: 18.sp),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              'استكمال من ${VideoSeekMath.format(position)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.white12s400w(context)
                  .copyWith(color: Colors.white),
            ),
          ),
          SizedBox(width: 4.w),
          TextButton(
            key: restartKey,
            onPressed: onRestart,
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: Text(
              'من الأول',
              style: AppTextStyles.white12s400w(context).copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: Icon(Icons.close_rounded, color: Colors.white70, size: 16.sp),
          ),
        ],
      ),
    );
  }
}

/// Shown when the feed keeps stalling: offers to switch on the data saver
/// instead of leaving the viewer to find it in the settings sheet.
class VideoDataSaverHint extends StatelessWidget {
  const VideoDataSaverHint({
    super.key,
    required this.onEnable,
    required this.onDismiss,
  });

  static const Key hintKey = ValueKey('video_data_saver_hint');
  static const Key enableKey = ValueKey('video_data_saver_enable');

  final VoidCallback onEnable;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: hintKey,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.network_check_rounded, color: Colors.white, size: 18.sp),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              'الشبكة ضعيفة — تفتح وضع توفير البيانات؟',
              style: AppTextStyles.white12s400w(context)
                  .copyWith(color: Colors.white),
            ),
          ),
          SizedBox(width: 4.w),
          TextButton(
            key: enableKey,
            onPressed: onEnable,
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: Text(
              'تشغيل',
              style: AppTextStyles.white12s400w(context).copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: Icon(Icons.close_rounded, color: Colors.white70, size: 16.sp),
          ),
        ],
      ),
    );
  }
}

/// Brief "ten seconds back / forward" feedback for a double tap seek, shown on
/// the half of the screen that was tapped.
class VideoSeekFeedback extends StatelessWidget {
  const VideoSeekFeedback({super.key, required this.forward});

  static const Key feedbackKey = ValueKey('video_seek_feedback');

  final bool forward;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: forward ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.5,
        child: Center(
          child: Container(
            key: feedbackKey,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(40.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  forward
                      ? Icons.fast_forward_rounded
                      : Icons.fast_rewind_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  '١٠ ثوانٍ',
                  style: AppTextStyles.white12s400w(context)
                      .copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
