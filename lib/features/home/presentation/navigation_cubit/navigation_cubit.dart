import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppTab {
  profile,
  // categories, // Disabled temporarily.
  shorts,
}

class NavigationCubit extends Cubit<AppTab> {
  NavigationCubit(this._analytics) : super(AppTab.shorts) {
    _analytics.logScreen(_screenName(AppTab.shorts));
  }

  final AnalyticsService _analytics;

  void navigateTo(AppTab tab) {
    if (tab == state) return;
    emit(tab);
    _analytics.logScreen(_screenName(tab));
  }

  String _screenName(AppTab tab) => switch (tab) {
        AppTab.profile => 'profile',
        AppTab.shorts => 'shorts',
      };
}
