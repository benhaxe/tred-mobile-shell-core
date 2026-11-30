import 'package:flutter/material.dart';

import 'package:tred_mobile_shell_core/events/navigation_events.dart';

/// Generic system-level events — product-agnostic.

/// All modules have been initialized and are ready
class ModulesInitializedEvent {
  const ModulesInitializedEvent();
}

/// Application is ready to handle user interactions
class AppReadyEvent {
  const AppReadyEvent();
}

/// Application is shutting down
class AppShutdownEvent {
  const AppShutdownEvent();
}

/// Show a global loading overlay.
///
/// Call [configure] once at app startup to register the overlay widget and
/// an [OverlayState] getter. Fire via [BaseViewModel.publishEvent].
class ShowLoadingEvent extends NavigationEvent<void> {
  static WidgetBuilder? _builder;
  static OverlayState Function()? _overlayGetter;
  static OverlayEntry? _entry;

  static void configure(
    WidgetBuilder builder, {
    required OverlayState Function() overlay,
  }) {
    _builder = builder;
    _overlayGetter = overlay;
  }

  @override
  Future<void> navigate(BuildContext context) async {
    await super.navigate(context);
    if (_entry != null || _builder == null || _overlayGetter == null) return;
    _entry = OverlayEntry(builder: _builder!);
    _overlayGetter!().insert(_entry!);
  }
}

/// Hide the global loading overlay.
class HideLoadingEvent extends NavigationEvent<void> {
  @override
  Future<void> navigate(BuildContext context) async {
    await super.navigate(context);
    ShowLoadingEvent._entry?.remove();
    ShowLoadingEvent._entry = null;
  }
}

/// Show a toast notification from anywhere in the app.
///
/// Call [configure] once at app startup to wire the widget builder.
/// [variantIndex]: 0 = error · 1 = success · 2 = warning · 3 = info.
/// The design kit maps this index to its own variant enum.
class ShowToastEvent extends NavigationEvent<void> {
  ShowToastEvent({required this.message, this.title}) : variantIndex = 0;
  ShowToastEvent.success({required this.message, this.title})
      : variantIndex = 1;
  ShowToastEvent.warning({required this.message, this.title})
      : variantIndex = 2;
  ShowToastEvent.info({required this.message, this.title}) : variantIndex = 3;

  final String message;
  final String? title;
  final int variantIndex;

  static Widget Function(BuildContext, ShowToastEvent, VoidCallback)? _builder;
  static OverlayState Function()? _overlayGetter;

  static void configure({
    required Widget Function(BuildContext, ShowToastEvent, VoidCallback)
        builder,
    required OverlayState Function() overlay,
  }) {
    _builder = builder;
    _overlayGetter = overlay;
  }

  bool _navigated = false;

  @override
  Future<void> navigate(BuildContext context) async {
    if (_navigated) return;
    _navigated = true;
    await super.navigate(context);
    if (_builder == null || _overlayGetter == null) return;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _builder!(ctx, this, () => entry.remove()),
    );
    _overlayGetter!().insert(entry);
  }
}
