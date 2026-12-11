import 'dart:typed_data';

import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The still shown behind a video while it is loading.
///
/// Preference order: a frame grabbed from the cached file, the server's
/// thumbnail, then a branded placeholder. Something recognisable beats the
/// black rectangle the feed used to show.
class VideoPoster extends StatelessWidget {
  const VideoPoster({super.key, this.thumbnailUrl, this.posterBytes});

  final String? thumbnailUrl;
  final Uint8List? posterBytes;

  @override
  Widget build(BuildContext context) {
    if (posterBytes != null) {
      return Image.memory(
        posterBytes!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => const _PosterPlaceholder(),
      );
    }

    final url = thumbnailUrl;
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => const _PosterPlaceholder(),
      );
    }

    return const _PosterPlaceholder();
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.surface,
            Colors.black,
          ],
        ),
      ),
      child: Center(
        child: Opacity(
          opacity: 0.12,
          child: Image.asset(
            AppImages.logo,
            width: 120.w,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// The loading indicator over a video.
///
/// While the video is still opening it gets a scrim, a spinner and a label;
/// while an already playing video stalls it only gets the small spinner, so
/// the picture isn't hidden by a full scrim every time the network hiccups.
class VideoLoadingOverlay extends StatelessWidget {
  const VideoLoadingOverlay({
    super.key,
    required this.isBuffering,
    this.label = 'جارٍ تحميل الفيديو',
  });

  final bool isBuffering;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (isBuffering) {
      return IgnorePointer(
        child: Center(
          child: SizedBox(
            width: 34.w,
            height: 34.w,
            child: const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            ),
          ),
        ),
      );
    }

    return IgnorePointer(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.35),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 34.w,
                height: 34.w,
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                label,
                style: AppTextStyles.white12s400w(context)
                    .copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
