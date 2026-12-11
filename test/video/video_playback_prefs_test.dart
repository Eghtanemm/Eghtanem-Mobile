import 'package:egtanem_application/features/video/presentation/utils/video_playback_prefs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    VideoPlaybackPrefs.resetForTest();
  });

  test('starts unmuted at normal speed with the data saver off', () async {
    await VideoPlaybackPrefs.load();

    expect(VideoPlaybackPrefs.isMuted, isFalse);
    expect(VideoPlaybackPrefs.playbackSpeed, 1.0);
    expect(VideoPlaybackPrefs.dataSaver, isFalse);
    expect(VideoPlaybackPrefs.lastVideoId, isNull);
  });

  test('mute and speed survive a reload', () async {
    await VideoPlaybackPrefs.setMuted(true);
    await VideoPlaybackPrefs.setPlaybackSpeed(1.5);

    VideoPlaybackPrefs.resetForTest();
    await VideoPlaybackPrefs.load();

    expect(VideoPlaybackPrefs.isMuted, isTrue);
    expect(VideoPlaybackPrefs.playbackSpeed, 1.5);
  });

  test('the data saver setting survives a reload', () async {
    await VideoPlaybackPrefs.setDataSaver(true);

    VideoPlaybackPrefs.resetForTest();
    await VideoPlaybackPrefs.load();

    expect(VideoPlaybackPrefs.dataSaver, isTrue);
  });

  test('a speed outside the offered list falls back to 1x', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'video_speed': 3.5,
    });
    VideoPlaybackPrefs.resetForTest();

    await VideoPlaybackPrefs.load();

    expect(VideoPlaybackPrefs.playbackSpeed, 1.0);
  });

  test('remembers the last video', () async {
    await VideoPlaybackPrefs.setLastVideoId(42);

    VideoPlaybackPrefs.resetForTest();
    await VideoPlaybackPrefs.load();

    expect(VideoPlaybackPrefs.lastVideoId, 42);
  });

  test('saves and returns a resume position', () async {
    await VideoPlaybackPrefs.savePosition(
      7,
      position: const Duration(seconds: 45),
      duration: const Duration(minutes: 2),
    );

    expect(
      await VideoPlaybackPrefs.resumePosition(7),
      const Duration(seconds: 45),
    );
  });

  test('a position at the very start is not remembered', () async {
    await VideoPlaybackPrefs.savePosition(
      7,
      position: const Duration(seconds: 1),
      duration: const Duration(minutes: 2),
    );

    expect(await VideoPlaybackPrefs.resumePosition(7), isNull);
  });

  test('a finished video starts over next time', () async {
    await VideoPlaybackPrefs.savePosition(
      7,
      position: const Duration(seconds: 45),
      duration: const Duration(minutes: 2),
    );
    expect(await VideoPlaybackPrefs.resumePosition(7), isNotNull);

    // Watched to the end: the position is dropped rather than resumed.
    await VideoPlaybackPrefs.savePosition(
      7,
      position: const Duration(seconds: 119),
      duration: const Duration(minutes: 2),
    );

    expect(await VideoPlaybackPrefs.resumePosition(7), isNull);
  });

  test('restarting clears the remembered position', () async {
    await VideoPlaybackPrefs.savePosition(
      7,
      position: const Duration(seconds: 45),
      duration: const Duration(minutes: 2),
    );

    await VideoPlaybackPrefs.clearPosition(7);

    expect(await VideoPlaybackPrefs.resumePosition(7), isNull);
  });

  test('only the most recent videos keep a position', () async {
    const int total = VideoPlaybackPrefs.maxRememberedPositions + 5;

    for (var id = 1; id <= total; id++) {
      await VideoPlaybackPrefs.savePosition(
        id,
        position: const Duration(seconds: 30),
        duration: const Duration(minutes: 2),
      );
    }

    // The first five were evicted to keep the list bounded.
    expect(await VideoPlaybackPrefs.resumePosition(1), isNull);
    expect(await VideoPlaybackPrefs.resumePosition(5), isNull);
    expect(await VideoPlaybackPrefs.resumePosition(6), isNotNull);
    expect(await VideoPlaybackPrefs.resumePosition(total), isNotNull);
  });
}
