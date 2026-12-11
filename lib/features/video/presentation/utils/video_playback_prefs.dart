import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Playback preferences shared by every video card in the feed, plus the
/// resume state: the video the viewer was last on and the position each video
/// was left at.
///
/// Unlike the session-only mute flag this file used to hold, everything here
/// is persisted, so mute, speed and data saver survive both a swipe to the
/// next video and an app restart. The values are cached in memory after
/// [load] so a card can read them synchronously while it builds; every setter
/// writes through to [SharedPreferences].
class VideoPlaybackPrefs {
  VideoPlaybackPrefs._();

  static const String _mutedKey = 'video_muted';
  static const String _speedKey = 'video_speed';
  static const String _dataSaverKey = 'video_data_saver';
  static const String _lastVideoIdKey = 'video_last_video_id';
  static const String _positionPrefix = 'video_position_';
  static const String _positionIndexKey = 'video_position_index';

  /// Playback speeds offered in the video settings sheet.
  static const List<double> speedOptions = <double>[1.0, 1.25, 1.5, 2.0];

  /// How many videos keep a resume position. The oldest entry is dropped once
  /// the list grows past this, so the preference file can't grow forever.
  static const int maxRememberedPositions = 100;

  /// A position closer than this to the start isn't worth resuming from.
  static const Duration minResumePosition = Duration(seconds: 3);

  /// A position closer than this to the end means the video was finished, so
  /// the next visit starts from the beginning instead.
  static const Duration endTolerance = Duration(seconds: 2);

  static bool _isMuted = false;
  static double _playbackSpeed = 1.0;
  static bool _dataSaver = false;
  static int? _lastVideoId;

  static bool get isMuted => _isMuted;
  static double get playbackSpeed => _playbackSpeed;
  static bool get dataSaver => _dataSaver;
  static int? get lastVideoId => _lastVideoId;

  /// Loads the persisted values into memory. Called once from `main`; safe to
  /// call again.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isMuted = prefs.getBool(_mutedKey) ?? false;
    _playbackSpeed = _sanitizeSpeed(prefs.getDouble(_speedKey));
    _dataSaver = prefs.getBool(_dataSaverKey) ?? false;
    final lastId = prefs.getInt(_lastVideoIdKey);
    _lastVideoId = (lastId != null && lastId > 0) ? lastId : null;
  }

  static Future<void> setMuted(bool muted) async {
    if (_isMuted == muted) return;
    _isMuted = muted;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mutedKey, muted);
  }

  static Future<void> setPlaybackSpeed(double speed) async {
    final sanitized = _sanitizeSpeed(speed);
    if (_playbackSpeed == sanitized) return;
    _playbackSpeed = sanitized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_speedKey, sanitized);
  }

  static Future<void> setDataSaver(bool enabled) async {
    if (_dataSaver == enabled) return;
    _dataSaver = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dataSaverKey, enabled);
  }

  /// Remembers the video the viewer is on so the feed reopens on it.
  static Future<void> setLastVideoId(int? id) async {
    if (_lastVideoId == id) return;
    _lastVideoId = id;
    final prefs = await SharedPreferences.getInstance();
    if (id == null || id <= 0) {
      await prefs.remove(_lastVideoIdKey);
    } else {
      await prefs.setInt(_lastVideoIdKey, id);
    }
  }

  static Future<Duration?> resumePosition(int videoId) async {
    final prefs = await SharedPreferences.getInstance();
    final milliseconds = prefs.getInt('$_positionPrefix$videoId');
    if (milliseconds == null || milliseconds <= 0) return null;
    return Duration(milliseconds: milliseconds);
  }

  /// Stores where [videoId] was left, or clears it when the position is too
  /// close to either end to be worth resuming from.
  static Future<void> savePosition(
    int videoId, {
    required Duration position,
    required Duration duration,
  }) async {
    final finished =
        duration > Duration.zero && position > duration - endTolerance;
    if (position < minResumePosition || finished) {
      await clearPosition(videoId);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_positionPrefix$videoId', position.inMilliseconds);

    final index = prefs.getStringList(_positionIndexKey) ?? <String>[];
    final key = videoId.toString();
    index
      ..remove(key)
      ..add(key);
    while (index.length > maxRememberedPositions) {
      final evicted = index.removeAt(0);
      await prefs.remove('$_positionPrefix$evicted');
    }
    await prefs.setStringList(_positionIndexKey, index);
  }

  static Future<void> clearPosition(int videoId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_positionPrefix$videoId');
    final index = prefs.getStringList(_positionIndexKey);
    if (index == null || !index.contains(videoId.toString())) return;
    index.remove(videoId.toString());
    await prefs.setStringList(_positionIndexKey, index);
  }

  static double _sanitizeSpeed(double? speed) {
    if (speed == null) return 1.0;
    return speedOptions.contains(speed) ? speed : 1.0;
  }

  /// Drops the in-memory cache so a test starts from the defaults.
  @visibleForTesting
  static void resetForTest() {
    _isMuted = false;
    _playbackSpeed = 1.0;
    _dataSaver = false;
    _lastVideoId = null;
  }
}
