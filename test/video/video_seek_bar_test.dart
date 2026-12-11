import 'package:egtanem_application/features/video/presentation/widgets/video_seek_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../support/fake_video_player_platform.dart';

void main() {
  late FakeVideoPlayerPlatform platform;
  late VideoPlayerController controller;

  setUp(() async {
    platform = FakeVideoPlayerPlatform(
      duration: const Duration(minutes: 2),
    );
    VideoPlayerPlatform.instance = platform;
    controller = VideoPlayerController.networkUrl(
      Uri.parse('https://example.test/video.mp4'),
    );
    await controller.initialize();
  });

  tearDown(() async {
    await controller.dispose();
    await platform.close();
  });

  Future<void> pumpBar(
    WidgetTester tester, {
    bool visible = true,
    VoidCallback? onScrubStart,
    VoidCallback? onScrubEnd,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: SizedBox(
              width: 300,
              child: VideoSeekBar(
                controller: controller,
                visible: visible,
                onScrubStart: onScrubStart,
                onScrubEnd: onScrubEnd,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('dragging to the right seeks forward', (tester) async {
    await pumpBar(tester);

    await tester.drag(find.byType(VideoSeekBar), const Offset(150, 0));
    await tester.pump();

    // From the middle of a 300px bar to its right edge: the end of the video.
    expect(platform.seeks, isNotEmpty);
    expect(platform.seeks.last, const Duration(minutes: 2));
  });

  testWidgets('dragging to the far left restarts the video', (tester) async {
    controller.seekTo(const Duration(minutes: 1));
    await tester.pump();
    await pumpBar(tester);

    await tester.drag(find.byType(VideoSeekBar), const Offset(-200, 0));
    await tester.pump();

    expect(platform.seeks.last, Duration.zero);
  });

  testWidgets('the video keeps playing through a scrub', (tester) async {
    await controller.play();
    await tester.pump();
    await pumpBar(tester);
    final callsBeforeScrub = platform.calls.length;

    await tester.drag(find.byType(VideoSeekBar), const Offset(60, 0));
    await tester.pump();

    expect(platform.seeks, isNotEmpty);
    expect(platform.isPlaying, isTrue);
    expect(
      platform.calls.skip(callsBeforeScrub),
      isNot(contains('pause')),
      reason: 'scrubbing must not interrupt playback',
    );

    // Stop the player's position poll timer before the test ends.
    await controller.pause();
    await tester.pump();
  });

  testWidgets('reports the start and end of a scrub', (tester) async {
    final events = <String>[];
    await pumpBar(
      tester,
      onScrubStart: () => events.add('start'),
      onScrubEnd: () => events.add('end'),
    );

    final gesture = await tester
        .startGesture(tester.getCenter(find.byType(VideoSeekBar)));
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(events, ['start']);

    await gesture.up();
    await tester.pump();
    expect(events, ['start', 'end']);
  });

  testWidgets('is not interactive while hidden', (tester) async {
    await pumpBar(tester, visible: false);

    await tester.drag(find.byType(VideoSeekBar), const Offset(150, 0));
    await tester.pump();

    expect(platform.seeks, isEmpty);
  });
}
