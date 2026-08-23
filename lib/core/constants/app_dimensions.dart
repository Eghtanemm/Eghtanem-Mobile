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
  /// content area (capsule height + visual margin under it).
  ///
  /// System navigation inset is handled once in [MaterialApp.builder]
  /// (`main.dart`), so callers must not add [MediaQuery.viewPadding]
  /// again here.
  static const double navBarTotalHeight = navBarHeight + navBarBottomMargin;

  /// [base] plus the floating nav footprint, so bottom-anchored overlays
  /// (progress bar, action buttons, feed skeleton) sit above the capsule.
  ///
  /// System inset is applied once in `MaterialApp.builder` (`main.dart`).
  static double contentAboveNavBar(double base) => base + navBarTotalHeight;
}
