import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:get_it/get_it.dart';
import 'package:tred_mobile_shell_core/interfaces/micro_app.dart';

/// Thrown when a micro-app is registered under an id already in use.
class DuplicateMicroAppRegistrationException implements Exception {
  DuplicateMicroAppRegistrationException(this.id);

  final String id;

  @override
  String toString() =>
      'DuplicateMicroAppRegistrationException: micro-app id "$id" '
      'is already registered.';
}

/// Hosts registered [MicroApp]s: opens an id-scoped GetIt scope for each,
/// drives lifecycle, and aggregates translations and deep-link dispatch.
///
/// Shared deps live in the root locator and resolve via scope fall-through.
/// Router aggregation is left to the host app — call [apps] and iterate.
class MicroAppHost {
  MicroAppHost({required GetIt locator}) : _locator = locator;

  final GetIt _locator;
  final List<MicroApp> _apps = [];
  final Set<String> _active = {};
  bool _started = false;

  /// Registered micro-apps, in priority order once [start] has run.
  List<MicroApp> get apps => List.unmodifiable(_apps);

  /// The default micro-app (highest priority) — the fallback for un-prefixed
  /// deep links and the standalone launch target.
  MicroApp get defaultApp => _apps.first;

  /// The GetIt scope name a micro-app's owned deps are registered under.
  static String scopeNameFor(String id) => 'micro_app:$id';

  void register(MicroApp app) {
    if (_started) {
      throw StateError('MicroAppHost.register called after start().');
    }
    if (_apps.any((registered) => registered.id == app.id)) {
      throw DuplicateMicroAppRegistrationException(app.id);
    }
    _apps.add(app);
  }

  /// Sorts by priority, then activates only the default app.
  /// Guest micro-apps stay dormant until [enter] is called.
  Future<void> start() async {
    if (_started) return;
    _apps.sort((a, b) => b.priority.compareTo(a.priority));
    _started = true;
    await _activate(defaultApp);
  }

  /// Enters a guest micro-app — pushes its id scope, calls [MicroApp.provide]
  /// and [MicroApp.initialize].
  Future<void> enter(String id) async {
    final app = _appById(id);
    if (app == null || app.id == defaultApp.id || _active.contains(id)) return;
    await _activate(app);
  }

  /// Exits a guest micro-app — calls [MicroApp.dispose] and drops its scope.
  Future<void> exit(String id) async {
    if (id == defaultApp.id || !_active.contains(id)) return;
    await _appById(id)!.dispose();
    await _locator.dropScope(scopeNameFor(id));
    _active.remove(id);
  }

  Future<void> _activate(MicroApp app) async {
    _locator.pushNewScope(
      scopeName: scopeNameFor(app.id),
      init: (scope) => app.provide(scope),
    );
    _active.add(app.id);
    await app.initialize();
  }

  /// Disposes every active micro-app — guests first, default last.
  Future<void> stop() async {
    for (final app in _apps.reversed) {
      if (!_active.contains(app.id)) continue;
      await app.dispose();
      await _locator.dropScope(scopeNameFor(app.id));
    }
    _active.clear();
    _apps.clear();
    _started = false;
  }

  /// Aggregates every micro-app's routes into a single [RootStackRouter].
  ///
  /// Uses [RootStackRouter.build] introduced in auto_route 11.x. The returned
  /// router is ready to pass directly to [MaterialApp.router] or similar.
  RootStackRouter buildRootRouter() => RootStackRouter.build(
        routes: [for (final app in _apps) ...app.buildRouter().routes],
        defaultRouteType: const RouteType.adaptive(),
      );

  /// Union of every micro-app's supported locales, order-preserving and de-duped.
  List<Locale> aggregateSupportedLocales() {
    final seen = <Locale>{};
    return [
      for (final app in _apps)
        ...app.buildTranslation().supportedLocales.where(seen.add),
    ];
  }

  /// Translation contributions of every non-default micro-app.
  ///
  /// The host app converts each [MicroAppTranslations] into whichever loader
  /// its l10n library expects — no loader type leaks into this contract.
  List<MicroAppTranslations> aggregateTranslations() => [
        for (final app in _apps)
          if (app.id != defaultApp.id) app.buildTranslation(),
      ];

  /// Dispatches [link] to the owning micro-app (first path segment == id),
  /// stripping the `/$id` prefix before calling the handler.
  ///
  /// Falls back to [defaultApp] for un-prefixed or unrecognised links.
  Future<List<PageRouteInfo>?> dispatchDeepLink(Uri link) async {
    final segments = link.pathSegments;
    if (segments.isNotEmpty) {
      final owner = _appById(segments.first);
      if (owner != null) {
        final relative = Uri(
          path: '/${segments.sublist(1).join('/')}',
          query: link.hasQuery ? link.query : null,
        );
        final handled = await owner.deeplinkHandler?.handle(relative);
        if (handled != null) return handled;
      }
    }
    return defaultApp.deeplinkHandler?.handle(link);
  }

  MicroApp? _appById(String id) {
    for (final app in _apps) {
      if (app.id == id) return app;
    }
    return null;
  }
}
