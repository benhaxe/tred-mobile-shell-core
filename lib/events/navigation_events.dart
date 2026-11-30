import 'package:flutter/material.dart';

/// Generic navigation events — product-agnostic.
/// Product packages (e.g. shell_core) add their own domain-specific nav events
/// by importing this file and declaring additional event classes.

/// Navigate to a specific route by path
final class NavigateToRouteEvent {
  NavigateToRouteEvent(
    this.route, {
    this.arguments,
    this.replace = false,
    this.clearStack = false,
  });

  final String route;
  final Map<String, dynamic>? arguments;
  final bool replace;
  final bool clearStack;
}

/// Navigate back with optional result
final class NavigateBackEvent {
  NavigateBackEvent([this.result]);
  final dynamic result;
}

/// Show a modal/dialog by route name
final class ShowModalEvent {
  ShowModalEvent(this.routeName, {this.modalData, this.isDismissible = true});

  final String routeName;
  final Map<String, dynamic>? modalData;
  final bool isDismissible;
}

/// Dismiss current modal
final class DismissModalEvent {
  DismissModalEvent([this.result]);
  final dynamic result;
}

/// Navigation context changed (for analytics)
final class NavigationContextChangedEvent {
  NavigationContextChangedEvent({
    required this.currentRoute,
    required this.currentModule,
    required this.breadcrumbs,
  });

  final String currentRoute;
  final String currentModule;
  final List<String> breadcrumbs;
}

/// Navigation event that exposes a [BuildContext] for navigation actions.
///
/// [SurdStatefulScreen] (and [BaseStatefulScreen]) subscribe to a ViewModel's
/// [navigationEvents] stream and call [navigate] with the correct context.
abstract class NavigationEvent<T> {
  NavigationEvent();
  bool _contentHandled = false;

  bool get isContentHandled => _contentHandled;

  @mustCallSuper
  Future<T?> navigate(BuildContext context) async {
    if (_contentHandled) return null;
    _contentHandled = true;
    return null;
  }
}
