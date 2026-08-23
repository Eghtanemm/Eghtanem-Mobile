class DeepLinks {
  static const String scheme = 'https';
  static const String host = 'eghtanem.testworks.top';
  static const String customScheme = 'egtanem';
  static const String customHost = 'app';

  /// Same as `applicationId` in android/app/build.gradle.
  /// Play listing URL works as soon as the app is published (or a draft listing exists).
  static const String androidPackageId = 'com.eghtanem.app';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$androidPackageId';

  /// Numeric Apple ID from App Store Connect (App Information), not the bundle id.
  /// Create the app record there to get this id before the first submission.
  static const String appStoreId = '';
  static String get appStoreUrl =>
      appStoreId.isEmpty ? '' : 'https://apps.apple.com/app/id$appStoreId';
}
