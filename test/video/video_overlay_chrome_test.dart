import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_overlay_chrome.dart';
import 'package:egtanem_application/features/video/presentation/widgets/video_status_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../support/fake_video_player_platform.dart';

void main() {
  // A realistic phone viewport: the overlay is laid out with flutter_screenutil
  // against a 360x690 design, so the default 800x600 test surface would scale
  // everything up and overflow.
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3.0;
  });

  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  late FakeVideoPlayerPlatform platform;
  late VideoPlayerController controller;
  late Video video;

  setUp(() async {
    platform = FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = platform;
    controller = VideoPlayerController.networkUrl(
      Uri.parse('https://example.test/video.mp4'),
    );
    await controller.initialize();
    video = Video(
      id: 7,
      title: 'عنوان المقطع',
      description: 'وصف قصير للمقطع',
      engagementOverview: EngagementOverview(likes: 1200, comments: 34),
    );
  });

  tearDown(() async {
    await controller.dispose();
    await platform.close();
  });

  Future<void> pumpChrome(
    WidgetTester tester, {
    double opacity = 1,
    bool ignoring = false,
    Duration? resumedFrom,
    bool showDataSaverHint = false,
    VoidCallback? onResumeRestart,
    VoidCallback? onEnableDataSaver,
    ValueChanged<double>? onSpeedSelected,
    ValueChanged<bool>? onDataSaverChanged,
    VoidCallback? onRestart,
    VoidCallback? onLike,
  }) {
    return tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                Positioned.fill(
                  child: VideoOverlayChrome(
                    video: video,
                    controller: controller,
                    opacity: opacity,
                    ignoring: ignoring,
                    isMuted: false,
                    onLikePressed: onLike ?? () {},
                    onCommentsPressed: () {},
                    onSharePressed: () {},
                    onMuteToggled: () {},
                    onSettingsPressed: () {},
                    resumedFrom: resumedFrom,
                    onResumeRestart: onResumeRestart ?? () {},
                    onResumeDismiss: () {},
                    showDataSaverHint: showDataSaverHint,
                    onEnableDataSaver: onEnableDataSaver ?? () {},
                    onDismissDataSaverHint: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the actions and the progress bar, and keeps the caption hidden',
      (tester) async {
    await pumpChrome(tester);

    // The caption stays off, as it was before the fade work.
    expect(find.byKey(VideoCaption.captionKey), findsNothing);
    expect(find.text('عنوان المقطع'), findsNothing);
    expect(find.byKey(VideoInteractionPanel.panelKey), findsOneWidget);
    expect(find.text('1.2k'), findsOneWidget);
    expect(find.text('34'), findsOneWidget);
    expect(find.byKey(VideoResumeChip.chipKey), findsNothing);
    expect(find.byKey(VideoDataSaverHint.hintKey), findsNothing);
  });

  testWidgets('the whole overlay fades together', (tester) async {
    await pumpChrome(tester, opacity: 0.4);

    final fade = tester.widget<AnimatedOpacity>(
      find.byKey(VideoOverlayChrome.chromeKey),
    );
    expect(fade.opacity, 0.4);
  });

  testWidgets('a hidden overlay ignores touches', (tester) async {
    await pumpChrome(tester, opacity: 0, ignoring: true);

    final ignore = tester.widget<IgnorePointer>(
      find.ancestor(
        of: find.byKey(VideoOverlayChrome.chromeKey),
        matching: find.byType(IgnorePointer),
      ).first,
    );
    expect(ignore.ignoring, isTrue);
  });

  testWidgets('the resume chip offers to start over', (tester) async {
    var restarted = 0;
    await pumpChrome(
      tester,
      resumedFrom: const Duration(seconds: 45),
      onResumeRestart: () => restarted++,
    );

    expect(find.byKey(VideoResumeChip.chipKey), findsOneWidget);
    expect(find.text('استكمال من 0:45'), findsOneWidget);

    await tester.tap(find.byKey(VideoResumeChip.restartKey));
    await tester.pump();

    expect(restarted, 1);
  });

  testWidgets('the data saver hint can be accepted', (tester) async {
    var enabled = 0;
    await pumpChrome(
      tester,
      showDataSaverHint: true,
      onEnableDataSaver: () => enabled++,
    );

    expect(find.byKey(VideoDataSaverHint.hintKey), findsOneWidget);

    await tester.tap(find.byKey(VideoDataSaverHint.enableKey));
    await tester.pump();

    expect(enabled, 1);
  });

  testWidgets('the like button reports taps', (tester) async {
    var likes = 0;
    await pumpChrome(tester, onLike: () => likes++);

    await tester.tap(find.byKey(VideoInteractionPanel.likeKey));
    await tester.pump();

    expect(likes, 1);
  });

  testWidgets('the settings sheet offers the four speeds and the data saver',
      (tester) async {
    final speeds = <double>[];
    final dataSaver = <bool>[];
    var restarted = 0;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: VideoSettingsSheet(
              playbackSpeed: 1.0,
              dataSaver: false,
              onSpeedSelected: speeds.add,
              onDataSaverChanged: dataSaver.add,
              onRestart: () => restarted++,
            ),
          ),
        ),
      ),
    );

    expect(find.text('1x'), findsOneWidget);
    expect(find.text('1.25x'), findsOneWidget);
    expect(find.text('1.5x'), findsOneWidget);
    expect(find.text('2x'), findsOneWidget);
    expect(find.text('0.5x'), findsNothing);

    await tester.tap(find.text('1.5x'));
    await tester.pump();
    expect(speeds, [1.5]);

    await tester.tap(find.byKey(VideoSettingsSheet.dataSaverSwitchKey));
    await tester.pump();
    expect(dataSaver, [true]);

    await tester.tap(find.byKey(VideoSettingsSheet.restartKey));
    await tester.pump();
    expect(restarted, 1);
  });
}
