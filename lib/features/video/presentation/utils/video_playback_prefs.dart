/// Session-only playback preferences shared by every [VideoPlayerCard] in
/// the feed. Not persisted to disk on purpose — matches how most short-video
/// apps behave: mute is a "for this session" choice, not a permanent
/// account setting.
class VideoPlaybackPrefs {
  VideoPlaybackPrefs._();

  static bool isMuted = false;
}
