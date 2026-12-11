import 'package:egtanem_application/features/video/presentation/utils/video_seek_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const duration = Duration(minutes: 2);

  group('double tap', () {
    test('jumps ten seconds forward', () {
      expect(
        VideoSeekMath.doubleTapTarget(
          position: const Duration(seconds: 20),
          duration: duration,
          forward: true,
        ),
        const Duration(seconds: 30),
      );
    });

    test('jumps ten seconds back', () {
      expect(
        VideoSeekMath.doubleTapTarget(
          position: const Duration(seconds: 20),
          duration: duration,
          forward: false,
        ),
        const Duration(seconds: 10),
      );
    });

    test('never goes before the start', () {
      expect(
        VideoSeekMath.doubleTapTarget(
          position: const Duration(seconds: 4),
          duration: duration,
          forward: false,
        ),
        Duration.zero,
      );
    });

    test('never goes past the end', () {
      expect(
        VideoSeekMath.doubleTapTarget(
          position: const Duration(seconds: 115),
          duration: duration,
          forward: true,
        ),
        duration,
      );
    });
  });

  group('dragging the progress bar', () {
    test('maps the middle of the bar to the middle of the video', () {
      expect(
        VideoSeekMath.positionForFraction(0.5, duration),
        const Duration(minutes: 1),
      );
    });

    test('releasing at the far left restarts the video', () {
      expect(VideoSeekMath.positionForFraction(0.0, duration), Duration.zero);
      expect(
        VideoSeekMath.positionForFraction(
          VideoSeekMath.restartThreshold / 2,
          duration,
        ),
        Duration.zero,
      );
    });

    test('releasing at the far right lands on the end', () {
      expect(VideoSeekMath.positionForFraction(1.0, duration), duration);
    });

    test('a fraction outside 0..1 is clamped', () {
      expect(VideoSeekMath.positionForFraction(-3, duration), Duration.zero);
      expect(VideoSeekMath.positionForFraction(9, duration), duration);
    });

    test('a video without a duration seeks to zero instead of dividing by it',
        () {
      expect(
        VideoSeekMath.positionForFraction(0.5, Duration.zero),
        Duration.zero,
      );
    });
  });

  group('time labels', () {
    test('formats minutes and seconds', () {
      expect(VideoSeekMath.format(Duration.zero), '0:00');
      expect(VideoSeekMath.format(const Duration(seconds: 9)), '0:09');
      expect(VideoSeekMath.format(const Duration(minutes: 1, seconds: 5)),
          '1:05');
      expect(VideoSeekMath.format(const Duration(minutes: 12, seconds: 30)),
          '12:30');
    });
  });
}
