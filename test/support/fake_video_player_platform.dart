import 'dart:async';

import 'package:flutter/widgets.dart';
// The platform interface is a transitive dependency of video_player; the fake
// only exists for tests, so it is imported here rather than added to pubspec.
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// A stand-in for the real video player plugin.
///
/// It lets a widget test build a real [VideoPlayerController] (so the seek bar,
/// the overlay and the card can be exercised for real) without a device: the
/// "video" is whatever duration and size this fake reports, and every call the
/// player makes is recorded.
class FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  FakeVideoPlayerPlatform({
    this.duration = const Duration(seconds: 60),
    this.size = const Size(1080, 1920),
  });

  Duration duration;
  Size size;

  final List<String> calls = <String>[];
  final List<Duration> seeks = <Duration>[];

  Duration position = Duration.zero;
  bool isPlaying = false;
  bool isLooping = false;
  double volume = 1.0;
  double speed = 1.0;
  int _playerId = 1;

  /// Single-subscription on purpose: events added before the controller
  /// subscribes are buffered, which is how the `initialized` event gets
  /// through.
  final StreamController<VideoEvent> _events =
      StreamController<VideoEvent>();

  @override
  Future<void> init() async {}

  @override
  Future<int?> create(DataSource dataSource) async {
    calls.add('create');
    _events.add(
      VideoEvent(
        eventType: VideoEventType.initialized,
        duration: duration,
        size: size,
      ),
    );
    return _playerId;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events.stream;

  @override
  Future<void> dispose(int playerId) async {
    calls.add('dispose');
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {
    isLooping = looping;
    calls.add('setLooping:$looping');
  }

  @override
  Future<void> play(int playerId) async {
    isPlaying = true;
    calls.add('play');
  }

  @override
  Future<void> pause(int playerId) async {
    isPlaying = false;
    calls.add('pause');
  }

  @override
  Future<void> setVolume(int playerId, double volume) async {
    this.volume = volume;
    calls.add('setVolume:$volume');
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {
    this.speed = speed;
    calls.add('setPlaybackSpeed:$speed');
  }

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    this.position = position;
    seeks.add(position);
    calls.add('seekTo:${position.inMilliseconds}');
  }

  @override
  Future<Duration> getPosition(int playerId) async => position;

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.shrink();

  /// Pretends the player started or stopped buffering mid-playback.
  void emitBuffering({required bool buffering}) {
    _events.add(
      VideoEvent(
        eventType: buffering
            ? VideoEventType.bufferingStart
            : VideoEventType.bufferingEnd,
      ),
    );
  }

  Future<void> close() => _events.close();
}
