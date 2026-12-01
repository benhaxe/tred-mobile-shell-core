import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:get_it/get_it.dart';

/// The single contract every micro-app implements.
///
/// [id] is the isolation primitive that routing, translations, deep links and
/// DI scoping rely on — ensure uniqueness across all micro-apps in a host.
abstract class MicroApp {
  String get id;

  /// Registration and teardown order — higher runs first; default is 0.
  int get priority => 0;

  /// Registers the deps this micro-app OWNS into its id-scoped [scope].
  /// Shared singletons stay in the root locator and resolve via scope
  /// fall-through.
  void provide(GetIt scope);

  /// Returns the router that owns this micro-app's route tree.
  /// The host app is responsible for aggregating each micro-app's router.
  RootStackRouter buildRouter();

  /// Translation contribution — locales and asset path only.
  /// The host app constructs its own loader from these values so the contract
  /// stays decoupled from any specific l10n library.
  MicroAppTranslations buildTranslation();

  /// Handles deep links addressed to this micro-app.
  DeepLinkHandler? get deeplinkHandler => null;

  Future<void> initialize();
  Future<void> dispose();
}

/// A micro-app's translation contribution.
///
/// Intentionally carries no loader reference — the consuming host converts
/// [assetPath] into whichever [AssetLoader] its l10n library expects.
class MicroAppTranslations {
  const MicroAppTranslations({
    required this.supportedLocales,
    required this.assetPath,
  });

  final List<Locale> supportedLocales;
  final String assetPath;
}

/// Handles deep links under a micro-app's [MicroApp.id].
abstract class DeepLinkHandler {
  /// Called only for links whose first path segment matched the owning id;
  /// the host has stripped `/$id`, so [link] is relative. Returns routes when
  /// handled, null otherwise.
  Future<List<PageRouteInfo>?> handle(Uri link);
}
