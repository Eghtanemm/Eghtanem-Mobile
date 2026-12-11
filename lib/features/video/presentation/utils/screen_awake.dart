import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The bit that actually talks to the platform. Kept behind an interface so
/// tests can assert what the player asked for without a real device.
abstract class ScreenAwakeDriver {
  Future<void> enable();

  Future<void> disable();
}

/// Toggles the platform's "keep the screen on" flag through a small channel
/// implemented in `MainActivity.kt` (Android) and `AppDelegate.swift` (iOS).
///
/// A channel rather than a package: the app's Android toolchain is old
/// (Java 8 target, AGP 8.6) and a plugin that asks for newer Java would risk
/// breaking the client's build for one window flag.
class PlatformScreenAwakeDriver implements ScreenAwakeDriver {
  const PlatformScreenAwakeDriver();

  static const MethodChannel channel =
      MethodChannel('com.eghtanem.app/screen_awake');

  @override
  Future<void> enable() => channel.invokeMethod<void>('enable');

  @override
  Future<void> disable() => channel.invokeMethod<void>('disable');
}

/// Keeps the screen on while a video is playing.
///
/// The feed builds neighbouring pages ahead of time, so more than one card can
/// ask for this at once. Holders register with [acquire] and give the request
/// back with [release]; the screen stays on while at least one holder is
/// registered and the flag is dropped as soon as the last one lets go.
/// Failures are swallowed: a platform that refuses the request must never
/// break playback.
class ScreenAwake {
  ScreenAwake._();

  static ScreenAwakeDriver driver = const PlatformScreenAwakeDriver();

  static final Set<Object> _holders = <Object>{};

  /// True while at least one card is holding the screen on.
  static bool get isHeld => _holders.isNotEmpty;

  static Future<void> acquire(Object holder) async {
    final wasEmpty = _holders.isEmpty;
    _holders.add(holder);
    if (wasEmpty) await _setEnabled(true);
  }

  static Future<void> release(Object holder) async {
    final removed = _holders.remove(holder);
    if (removed && _holders.isEmpty) await _setEnabled(false);
  }

  static Future<void> _setEnabled(bool enabled) async {
    try {
      if (enabled) {
        await driver.enable();
      } else {
        await driver.disable();
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
          'Screen awake ${enabled ? 'enable' : 'disable'} failed: $error',
        );
      }
    }
  }

  @visibleForTesting
  static void resetForTest(ScreenAwakeDriver testDriver) {
    driver = testDriver;
    _holders.clear();
  }
}
