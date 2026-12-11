import 'package:egtanem_application/features/video/presentation/utils/video_seek_math.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// The thin progress bar under the video.
///
/// It only shows while the overlay controls are up (a touch brings it back),
/// and dragging it scrubs: the video keeps playing through the seek instead of
/// being paused and restarted. Releasing it near the left edge restarts the
/// video from the beginning.
class VideoSeekBar extends StatefulWidget {
  const VideoSeekBar({
    super.key,
    required this.controller,
    this.visible = true,
    this.onScrubStart,
    this.onScrubEnd,
  });

  /// Height of the touch target around the 3px track.
  static const double touchHeight = 32;

  final VideoPlayerController controller;
  final bool visible;

  /// Called when a drag starts, so the card can keep the controls open for the
  /// duration of the gesture.
  final VoidCallback? onScrubStart;
  final VoidCallback? onScrubEnd;

  @override
  State<VideoSeekBar> createState() => _VideoSeekBarState();
}

class _VideoSeekBarState extends State<VideoSeekBar> {
  /// Where the finger is while dragging, as a fraction of the bar width.
  /// Null when the viewer isn't dragging.
  double? _dragFraction;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return AnimatedOpacity(
      opacity: widget.visible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: !widget.visible,
        child: ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: widget.controller,
          builder: (context, value, _) {
            final duration = value.duration;
            final position = _dragFraction == null
                ? value.position
                : duration * _dragFraction!.clamp(0.0, 1.0);

            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (details) {
                    widget.onScrubStart?.call();
                    setState(() {
                      _dragFraction = _fractionAt(details.localPosition.dx, width);
                    });
                  },
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      _dragFraction = _fractionAt(details.localPosition.dx, width);
                    });
                  },
                  onHorizontalDragEnd: (_) => _finishScrub(duration),
                  onHorizontalDragCancel: () => _finishScrub(duration, seek: false),
                  child: SizedBox(
                    height: VideoSeekBar.touchHeight,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_dragFraction != null)
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: _TimeLabel(
                                position: position,
                                duration: duration,
                              ),
                            ),
                          ),
                        _Track(
                          progress: _fractionOf(position, duration),
                          buffered: _bufferedFraction(value),
                          playedColor: primary,
                          showThumb: _dragFraction != null,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _finishScrub(Duration duration, {bool seek = true}) {
    final fraction = _dragFraction;
    setState(() => _dragFraction = null);
    widget.onScrubEnd?.call();
    if (!seek || fraction == null) return;
    widget.controller.seekTo(
      VideoSeekMath.positionForFraction(fraction, duration),
    );
  }

  double _fractionAt(double dx, double width) {
    if (width <= 0) return 0;
    return (dx / width).clamp(0.0, 1.0);
  }

  double _fractionOf(Duration position, Duration duration) {
    if (duration.inMilliseconds <= 0) return 0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  double _bufferedFraction(VideoPlayerValue value) {
    if (value.duration.inMilliseconds <= 0 || value.buffered.isEmpty) return 0;
    final end = value.buffered.last.end;
    return (end.inMilliseconds / value.duration.inMilliseconds)
        .clamp(0.0, 1.0);
  }
}

class _Track extends StatelessWidget {
  const _Track({
    required this.progress,
    required this.buffered,
    required this.playedColor,
    required this.showThumb,
  });

  final double progress;
  final double buffered;
  final Color playedColor;
  final bool showThumb;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          FractionallySizedBox(
            widthFactor: buffered,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          FractionallySizedBox(
            widthFactor: progress,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: playedColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          if (showThumb)
            Align(
              alignment: Alignment(progress * 2 - 1, 0),
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: playedColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeLabel extends StatelessWidget {
  const _TimeLabel({required this.position, required this.duration});

  final Duration position;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '${VideoSeekMath.format(position)} / ${VideoSeekMath.format(duration)}',
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
