import 'dart:async';

import 'package:flutter/foundation.dart';

/// How visible the video's overlay controls are.
enum VideoChromeState {
  /// Fully visible.
  visible,

  /// Dimmed but still tappable: what happens after a few idle seconds.
  faded,

  /// Completely hidden ("clear display"), toggled by a long press.
  hidden,
}

/// Drives the fade of the video's overlay controls.
///
/// The behaviour asked for: after [fadeDelay] with no touch, the like,
/// comment, share, caption and settings controls drop to [fadedOpacity] so
/// they stop covering the video, but they don't disappear. Any touch brings
/// them back instantly. A paused video keeps them fully visible. A long press
/// hides them completely.
class VideoChromeController extends ChangeNotifier {
  VideoChromeController({this.fadeDelay = const Duration(seconds: 3)});

  static const double fadedOpacity = 0.4;

  final Duration fadeDelay;

  VideoChromeState _state = VideoChromeState.visible;
  Timer? _fadeTimer;
  bool _playing = true;
  bool _held = false;

  VideoChromeState get state => _state;

  bool get isFullyVisible => _state == VideoChromeState.visible;

  double get opacity => switch (_state) {
        VideoChromeState.visible => 1,
        VideoChromeState.faded => fadedOpacity,
        VideoChromeState.hidden => 0,
      };

  /// Tells the controller whether the video is playing. Pausing pins the
  /// controls open; resuming starts the idle countdown again.
  void setPlaying(bool playing) {
    if (_playing == playing) return;
    _playing = playing;

    if (!playing) {
      _cancelTimer();
      if (_state == VideoChromeState.faded) {
        _state = VideoChromeState.visible;
        notifyListeners();
      }
      return;
    }

    if (_state == VideoChromeState.visible) _scheduleFade();
  }

  /// Any touch on the video: back to full opacity immediately, and the idle
  /// countdown starts over.
  void touch() {
    if (_state != VideoChromeState.visible) {
      _state = VideoChromeState.visible;
      notifyListeners();
    }
    _scheduleFade();
  }

  /// Long press: hide the controls completely, or bring them back if they are
  /// already hidden.
  void toggleHidden() {
    if (_state == VideoChromeState.hidden) {
      _state = VideoChromeState.visible;
      notifyListeners();
      _scheduleFade();
    } else {
      _state = VideoChromeState.hidden;
      _cancelTimer();
      notifyListeners();
    }
  }

  /// Keeps the controls open while a gesture needs them, such as dragging the
  /// progress bar.
  void hold() {
    _held = true;
    _cancelTimer();
  }

  void release() {
    if (!_held) return;
    _held = false;
    if (_state == VideoChromeState.visible) _scheduleFade();
  }

  void _scheduleFade() {
    _cancelTimer();
    if (_held || !_playing || _state == VideoChromeState.hidden) return;

    _fadeTimer = Timer(fadeDelay, () {
      _fadeTimer = null;
      if (_state != VideoChromeState.visible || !_playing || _held) return;
      _state = VideoChromeState.faded;
      notifyListeners();
    });
  }

  void _cancelTimer() {
    _fadeTimer?.cancel();
    _fadeTimer = null;
  }

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
  }
}
