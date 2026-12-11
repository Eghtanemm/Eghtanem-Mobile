import 'package:flutter/material.dart';

/// Wraps the video surface with the gestures the viewer asked for:
///
/// * single tap: [onTap]
/// * double tap: [onDoubleTapAt] with the tap position, which the card turns
///   into a ten second jump forward or back. While zoomed in, a double tap
///   resets the zoom instead, which is the usual short-video behaviour.
/// * long press: [onLongPress]
/// * pinch: zooms the video up to [maxScale] to fill the screen. Pinching
///   back in returns it to its normal size, and a double tap does the same.
///
/// Every touch also reports [onTouch] so the overlay controls can come back.
class VideoGestureLayer extends StatefulWidget {
  const VideoGestureLayer({
    super.key,
    required this.child,
    required this.onTap,
    required this.onDoubleTapAt,
    required this.onLongPress,
    required this.onTouch,
    this.maxScale = 3.0,
  });

  /// Key on the [Transform] that applies the zoom, so a test can read the
  /// current scale.
  static const Key zoomTransformKey = ValueKey('video_zoom_transform');

  /// A pinch below this snaps the video back to its normal size.
  static const double resetBelowScale = 1.02;

  final Widget child;
  final VoidCallback onTap;
  final ValueChanged<Offset> onDoubleTapAt;
  final VoidCallback onLongPress;
  final VoidCallback onTouch;
  final double maxScale;

  @override
  State<VideoGestureLayer> createState() => _VideoGestureLayerState();
}

class _VideoGestureLayerState extends State<VideoGestureLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _resetController;
  Animation<double>? _resetAnimation;

  double _scale = 1.0;
  double _scaleAtGestureStart = 1.0;
  Offset _doubleTapPosition = Offset.zero;

  bool get isZoomed => _scale > VideoGestureLayer.resetBelowScale;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
        final animation = _resetAnimation;
        if (animation == null) return;
        setState(() => _scale = animation.value);
      });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _scaleAtGestureStart = _scale;
    widget.onTouch();
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    // One finger is a tap or a long press, not a zoom.
    if (details.pointerCount < 2) return;
    _resetController.stop();
    final next = (_scaleAtGestureStart * details.scale)
        .clamp(1.0, widget.maxScale)
        .toDouble();
    if (next == _scale) return;
    setState(() => _scale = next);
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    if (_scale <= VideoGestureLayer.resetBelowScale) {
      if (_scale != 1.0) _animateScaleTo(1.0);
      return;
    }
    if (_scale >= widget.maxScale - 0.01 && _scale != widget.maxScale) {
      _animateScaleTo(widget.maxScale);
    }
  }

  void _animateScaleTo(double target) {
    _resetAnimation = Tween<double>(begin: _scale, end: target).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOut),
    );
    _resetController
      ..reset()
      ..forward();
  }

  void _handleDoubleTap() {
    if (isZoomed) {
      _animateScaleTo(1.0);
      return;
    }
    widget.onDoubleTapAt(_doubleTapPosition);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => widget.onTouch(),
      onTap: widget.onTap,
      onDoubleTapDown: (details) => _doubleTapPosition = details.localPosition,
      onDoubleTap: _handleDoubleTap,
      onLongPress: widget.onLongPress,
      onScaleStart: _handleScaleStart,
      onScaleUpdate: _handleScaleUpdate,
      onScaleEnd: _handleScaleEnd,
      child: ClipRect(
        child: Transform.scale(
          key: VideoGestureLayer.zoomTransformKey,
          scale: _scale,
          alignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );
  }
}
