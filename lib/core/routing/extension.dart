import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

extension Navigation on BuildContext {
  Future<dynamic> pushNamed(String routeName, {Object? arguments}) {
    return push(routeName, extra: arguments);
  }

  Future<dynamic> pushReplacementNamed(String routeName, {Object? arguments}) {
    pushReplacement(routeName, extra: arguments);
    return Future.value();
  }

  Future<dynamic> pushNamedAndRemoveUntil(String routeName,
      {Object? arguments, required RoutePredicate predicate}) {
    go(routeName, extra: arguments);
    return Future.value();
  }

  void pop() => Navigator.of(this).pop();
}
