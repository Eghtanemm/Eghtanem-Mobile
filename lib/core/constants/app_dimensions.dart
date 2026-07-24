/// Shared layout constants for the floating bottom navigation bar
/// (see [AppNavigationBar]/`navigation_page.dart`), so any screen that
/// draws content underneath it (like the video feed's caption and action
/// buttons) can keep that content clear of it instead of guessing a fixed
/// offset.
class AppDimensions {
  AppDimensions._();

  static const double navBarHeight = 70;
  static const double navBarBottomMargin = 24;

  /// Total space the floating nav bar occupies from the bottom of the
  /// screen, excluding the device's own safe-area inset (home indicator /
  /// gesture bar), which callers should add on top via
  /// `MediaQuery.viewPaddingOf(context).bottom`.
  static const double navBarTotalHeight = navBarHeight + navBarBottomMargin;
}
