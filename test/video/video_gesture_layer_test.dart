import 'package:egtanem_application/features/video/presentation/widgets/video_gesture_layer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late int taps;
  late int touches;
  late int longPresses;
  late List<Offset> doubleTaps;

  setUp(() {
    taps = 0;
    touches = 0;
    longPresses = 0;
    doubleTaps = <Offset>[];
  });

  Future<void> pumpLayer(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 800,
              child: VideoGestureLayer(
                onTap: () => taps++,
                onTouch: () => touches++,
                onLongPress: () => longPresses++,
                onDoubleTapAt: doubleTaps.add,
                child: Container(color: Colors.black),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double currentScale(WidgetTester tester) {
    final transform = tester.widget<Transform>(
      find.byKey(VideoGestureLayer.zoomTransformKey),
    );
    return transform.transform.getMaxScaleOnAxis();
  }

  Future<void> doubleTapAt(WidgetTester tester, Offset position) async {
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a single tap reports the tap and the touch', (tester) async {
    await pumpLayer(tester);

    await tester.tapAt(tester.getCenter(find.byType(VideoGestureLayer)));
    await tester.pump(const Duration(milliseconds: 400));

    expect(taps, 1);
    expect(touches, greaterThanOrEqualTo(1));
    expect(doubleTaps, isEmpty);
  });

  testWidgets('a double tap on the left half reports a left-side tap',
      (tester) async {
    await pumpLayer(tester);
    final rect = tester.getRect(find.byType(VideoGestureLayer));

    await doubleTapAt(tester, Offset(rect.left + 40, rect.center.dy));

    expect(doubleTaps, hasLength(1));
    expect(doubleTaps.single.dx, lessThan(rect.width / 2));
  });

  testWidgets('a double tap on the right half reports a right-side tap',
      (tester) async {
    await pumpLayer(tester);
    final rect = tester.getRect(find.byType(VideoGestureLayer));

    await doubleTapAt(tester, Offset(rect.right - 40, rect.center.dy));

    expect(doubleTaps, hasLength(1));
    expect(doubleTaps.single.dx, greaterThan(rect.width / 2));
  });

  testWidgets('a long press is reported', (tester) async {
    await pumpLayer(tester);

    await tester.longPressAt(tester.getCenter(find.byType(VideoGestureLayer)));
    await tester.pump();

    expect(longPresses, 1);
  });

  testWidgets('pinching out zooms the video in', (tester) async {
    await pumpLayer(tester);
    final center = tester.getCenter(find.byType(VideoGestureLayer));

    final first = await tester.startGesture(center - const Offset(20, 0));
    final second = await tester.startGesture(center + const Offset(20, 0));
    await first.moveBy(const Offset(-60, 0));
    await second.moveBy(const Offset(60, 0));
    await tester.pump();

    expect(currentScale(tester), greaterThan(1.5));

    await first.up();
    await second.up();
    await tester.pumpAndSettle();
  });

  testWidgets('pinching back in returns the video to its normal size',
      (tester) async {
    await pumpLayer(tester);
    final center = tester.getCenter(find.byType(VideoGestureLayer));

    final first = await tester.startGesture(center - const Offset(20, 0));
    final second = await tester.startGesture(center + const Offset(20, 0));
    await first.moveBy(const Offset(-60, 0));
    await second.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(currentScale(tester), greaterThan(1.5));

    // Fingers back together again.
    await first.moveBy(const Offset(60, 0));
    await second.moveBy(const Offset(-60, 0));
    await tester.pump();
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(currentScale(tester), 1.0);
  });

  testWidgets('while zoomed in, a double tap resets the zoom instead of seeking',
      (tester) async {
    await pumpLayer(tester);
    final center = tester.getCenter(find.byType(VideoGestureLayer));

    final first = await tester.startGesture(center - const Offset(20, 0));
    final second = await tester.startGesture(center + const Offset(20, 0));
    await first.moveBy(const Offset(-60, 0));
    await second.moveBy(const Offset(60, 0));
    await tester.pump();
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    expect(currentScale(tester), greaterThan(1.5));

    await doubleTapAt(tester, center);
    await tester.pumpAndSettle();

    expect(currentScale(tester), 1.0);
    expect(doubleTaps, isEmpty, reason: 'the double tap reset the zoom');
  });
}
