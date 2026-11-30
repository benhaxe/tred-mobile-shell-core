import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';

import 'package:tred_mobile_shell_core/interfaces/shell_module.dart';

/// Manages registration and lifecycle of shell modules.
class ModuleManager {
  static final ModuleManager _instance = ModuleManager._internal();
  factory ModuleManager() => _instance;
  ModuleManager._internal();

  final List<ShellModule> _modules = [];
  bool _initialized = false;

  List<ShellModule> get modules => List.unmodifiable(_modules);

  void registerModule(ShellModule module) {
    if (_modules.any((m) => m.name == module.name)) {
      throw StateError('Module ${module.name} is already registered');
    }
    for (final dependency in module.dependencies) {
      if (!_modules.any((m) => m.name == dependency)) {
        throw StateError(
          'Module ${module.name} depends on $dependency but it is not registered',
        );
      }
    }
    _modules.add(module);
    _modules.sort((a, b) => b.priority.compareTo(a.priority));
  }

  Future<void> initializeModules(GetIt serviceLocator) async {
    if (_initialized) return;
    for (final module in _modules) {
      await module.initialize();
      module.registerServices(serviceLocator);
      module.registerDependencies(serviceLocator);
    }
    _initialized = true;
  }

  Future<void> disposeModules() async {
    for (final module in _modules.reversed) {
      await module.dispose();
    }
    _modules.clear();
    _initialized = false;
  }

  List<AutoRoute> getAllRoutes() {
    final routes = <AutoRoute>[];
    for (final module in _modules) {
      routes.addAll(module.routes);
    }
    return routes;
  }

  ShellModule? getModule(String name) {
    try {
      return _modules.firstWhere((module) => module.name == name);
    } catch (_) {
      return null;
    }
  }

  bool hasModule(String name) => getModule(name) != null;
}
