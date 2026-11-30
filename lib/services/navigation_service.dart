import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/// Centralized navigation abstraction for the application.
///
/// This service wraps [StackRouter] and exposes a clean, testable,
/// module-safe API for all navigation actions.
class NavigationService {
  StackRouter? _router;

  /// Must be called once at app startup with the root [StackRouter].
  void initialize(StackRouter router) {
    _router = router;
  }

  /// Throws [StateError] if called before [initialize].
  StackRouter get router {
    if (_router == null) {
      throw StateError(
        'NavigationService has not been initialized. '
        'Call initialize() with a StackRouter before use.',
      );
    }
    return _router!;
  }

  Future<T?> push<T extends Object?>(PageRouteInfo route) {
    return router.push<T>(route);
  }

  void pop<T extends Object?>([T? result]) {
    router.popForced<T>(result);
  }

  Future<bool> maybePop<T extends Object?>([T? result]) {
    return router.maybePop<T>(result);
  }

  /// Replaces the current route — unlike [push], removes it from history.
  Future<void> replace(PageRouteInfo route) async {
    await router.replace(route);
  }

  /// Clears the entire stack and sets [route] as the new root.
  Future<void> replaceAll(PageRouteInfo route) async {
    router.replaceAll([route]);
  }

  /// Resets navigation history and enters [route] as a module root.
  Future<void> navigateToModule(PageRouteInfo route) async {
    router.replaceAll([route]);
  }

  void popUntil(RoutePredicate predicate) {
    router.popUntil(predicate);
  }

  void popUntilRoute(String routeName) {
    router.popUntilRouteWithName(routeName);
  }
}
