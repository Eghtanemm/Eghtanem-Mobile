/// Pure arithmetic behind the video seek controls, kept separate from the
/// widgets so it can be tested without a player.
class VideoSeekMath {
  VideoSeekMath._();

  /// How far a double tap jumps.
  static const Duration doubleTapStep = Duration(seconds: 10);

  /// Releasing the progress bar this close to the left edge restarts the
  /// video instead of seeking to a fraction of a second in.
  static const double restartThreshold = 0.03;

  static Duration clamp(Duration target, Duration duration) {
    if (target <= Duration.zero) return Duration.zero;
    if (duration <= Duration.zero) return Duration.zero;
    if (target >= duration) return duration;
    return target;
  }

  /// Where a double tap lands: [doubleTapStep] forward or back from
  /// [position], never before zero or past the end.
  static Duration doubleTapTarget({
    required Duration position,
    required Duration duration,
    required bool forward,
  }) {
    final target = forward
        ? position + doubleTapStep
        : position - doubleTapStep;
    return clamp(target, duration);
  }

  /// Where a drag that ended at [fraction] (0..1) of the bar width lands.
  static Duration positionForFraction(double fraction, Duration duration) {
    if (duration <= Duration.zero) return Duration.zero;
    final clamped = fraction.clamp(0.0, 1.0);
    if (clamped <= restartThreshold) return Duration.zero;
    return clamp(duration * clamped, duration);
  }

  /// `m:ss` for the seek labels.
  static String format(Duration position) {
    final totalSeconds = position.inSeconds < 0 ? 0 : position.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
