import 'package:flutter/services.dart' show appFlavor;

/// Build flavors of the app.
///
/// Selected with `flutter run --flavor staging` / `--flavor prod`.
/// (Android forbids flavor names starting with "test", hence `staging`.) Flutter
/// exposes the chosen flavor through [appFlavor]. When no native flavor is
/// set (e.g. iOS without schemes), `--dart-define=FLAVOR=staging` works too.
/// Anything unknown falls back to [Flavor.prod].
enum Flavor { staging, prod }

class FlavorConfig {
  FlavorConfig._();

  static const String _defineFlavor = String.fromEnvironment('FLAVOR');

  static const String testBaseUrl = 'https://test.eghtanem.com';

  static final Flavor flavor = _resolve();

  static bool get isStaging => flavor == Flavor.staging;
  static bool get isProd => flavor == Flavor.prod;

  /// Fixed API origin for this flavor, or `null` when the origin should come
  /// from Firebase Remote Config (prod).
  static String? get fixedBaseUrl => isStaging ? testBaseUrl : null;

  static Flavor _resolve() {
    final raw = (appFlavor ?? _defineFlavor).trim().toLowerCase();
    switch (raw) {
      case 'staging':
      case 'test':
        return Flavor.staging;
      default:
        return Flavor.prod;
    }
  }
}
