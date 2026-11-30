import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';

import 'package:tred_mobile_shell_core/services/logging_service.dart';

/// Base interface that all shell modules must implement.
abstract class ShellModule {
  /// Unique identifier for this module.
  String get name;

  /// Initialize module resources, called during app startup.
  Future<void> initialize();

  /// Clean up module resources, called during app shutdown.
  Future<void> dispose();

  /// Route definitions provided by this module.
  List<AutoRoute> get routes;

  /// Optional router configuration; if provided, the shell can delegate routing.
  RootStackRouter? get router => null;

  /// Base path for this module's routes (e.g. '/onboarding').
  String get basePath;

  /// Register services this module provides to the DI container.
  /// The base implementation automatically registers a logger for this module.
  void registerServices(GetIt serviceLocator) {
    serviceLocator.registerModuleLogger(name);
  }

  /// Register dependencies this module needs from other modules/services.
  void registerDependencies(GetIt serviceLocator);

  /// Priority for module loading order (higher = loaded first).
  int get priority => 0;

  /// Dependencies on other modules by name.
  List<String> get dependencies => [];

  /// Whether this module can be an entry point for the app.
  bool get isEntryPoint => false;
}
