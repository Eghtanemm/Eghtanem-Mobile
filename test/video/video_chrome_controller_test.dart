import 'package:egtanem_application/features/video/presentation/utils/video_chrome_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late VideoChromeController chrome;

  setUp(() => chrome = VideoChromeController());
  tearDown(() => chrome.dispose());

  testWidgets('controls fade to 40% after three idle seconds',
      (tester) async {
    chrome.touch();
    expect(chrome.opacity, 1.0);

    await tester.pump(const Duration(seconds: 2));
    expect(chrome.opacity, 1.0, reason: 'still inside the idle window');

    await tester.pump(const Duration(seconds: 2));
    expect(chrome.state, VideoChromeState.faded);
    expect(chrome.opacity, VideoChromeController.fadedOpacity);
  });

  testWidgets('a touch brings them back instantly and restarts the countdown',
      (tester) async {
    chrome.touch();
    await tester.pump(const Duration(seconds: 4));
    expect(chrome.state, VideoChromeState.faded);

    chrome.touch();
    expect(chrome.state, VideoChromeState.visible);
    expect(chrome.opacity, 1.0);

    // The countdown restarted rather than continuing from where it was.
    await tester.pump(const Duration(seconds: 2));
    expect(chrome.state, VideoChromeState.visible);
    await tester.pump(const Duration(seconds: 2));
    expect(chrome.state, VideoChromeState.faded);
  });

  testWidgets('pausing keeps the controls fully visible', (tester) async {
    chrome.setPlaying(false);

    await tester.pump(const Duration(seconds: 10));

    expect(chrome.state, VideoChromeState.visible);
    expect(chrome.opacity, 1.0);
  });

  testWidgets('resuming starts the fade countdown again', (tester) async {
    chrome.setPlaying(false);
    await tester.pump(const Duration(seconds: 10));
    expect(chrome.state, VideoChromeState.visible);

    chrome.setPlaying(true);
    await tester.pump(const Duration(seconds: 4));

    expect(chrome.state, VideoChromeState.faded);
  });

  testWidgets('a faded overlay is brought back when the video is paused',
      (tester) async {
    chrome.touch();
    await tester.pump(const Duration(seconds: 4));
    expect(chrome.state, VideoChromeState.faded);

    chrome.setPlaying(false);

    expect(chrome.state, VideoChromeState.visible);
  });

  testWidgets('a long press hides the controls completely, and again shows them',
      (tester) async {
    chrome.toggleHidden();
    expect(chrome.state, VideoChromeState.hidden);
    expect(chrome.opacity, 0.0);

    // Hidden stays hidden while playing: no fade timer brings it back.
    await tester.pump(const Duration(seconds: 10));
    expect(chrome.state, VideoChromeState.hidden);

    chrome.toggleHidden();
    expect(chrome.state, VideoChromeState.visible);

    // Let the idle countdown finish so no timer outlives the test.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a touch reveals the controls after a long press hid them',
      (tester) async {
    chrome.toggleHidden();
    expect(chrome.state, VideoChromeState.hidden);

    chrome.touch();

    expect(chrome.state, VideoChromeState.visible);
    expect(chrome.opacity, 1.0);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('holding keeps them open, for example while scrubbing',
      (tester) async {
    chrome.hold();

    await tester.pump(const Duration(seconds: 10));
    expect(chrome.state, VideoChromeState.visible);

    chrome.release();
    await tester.pump(const Duration(seconds: 4));
    expect(chrome.state, VideoChromeState.faded);
  });

  testWidgets('a disposed controller stops notifying', (tester) async {
    final controller = VideoChromeController();
    var notifications = 0;
    controller.addListener(() => notifications++);

    controller.touch();
    final before = notifications;
    controller.dispose();

    await tester.pump(const Duration(seconds: 5));
    expect(notifications, before);
  });
}
