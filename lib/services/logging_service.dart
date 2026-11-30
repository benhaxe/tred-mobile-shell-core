import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

/// Log levels for filtering messages
enum LogLevel { debug, info, warning, error }

/// Centralized logging service for shell and modules
class LoggingService {
  static final Map<String, LoggingService> _instances = {};

  final String name;

  // Private constructor to prevent direct instantiation
  LoggingService._(this.name);

  /// Create a logger for a specific module
  /// [moduleName] is required and must not be empty
  static LoggingService forModule(String moduleName) {
    if (moduleName.trim().isEmpty) {
      throw ArgumentError('Module name cannot be empty');
    }
    return _instances.putIfAbsent(
      moduleName,
      () => LoggingService._(moduleName),
    );
  }

  LogLevel _currentLevel = LogLevel.info;

  /// Set the minimum log level to display
  void setLogLevel(LogLevel level) {
    _currentLevel = level;
  }

  /// Log debug message
  void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (_shouldLog(LogLevel.debug)) {
      _log('DEBUG', message, error, stackTrace);
    }
  }

  /// Log info message
  void info(String message, [Object? error, StackTrace? stackTrace]) {
    if (_shouldLog(LogLevel.info)) {
      _log('INFO', message, error, stackTrace);
    }
  }

  /// Log warning message
  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    if (_shouldLog(LogLevel.warning)) {
      _log('WARNING', message, error, stackTrace);
    }
  }

  /// Log error message
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (_shouldLog(LogLevel.error)) {
      _log('ERROR', message, error, stackTrace);
    }
  }

  bool _shouldLog(LogLevel level) {
    return level.index >= _currentLevel.index;
  }

  void _log(
    String level,
    String message,
    Object? error,
    StackTrace? stackTrace,
  ) {
    final timestamp = DateTime.now().toIso8601String();
    debugPrint('[$timestamp] [$name] $level: $message');
    if (error != null) {
      debugPrint('Error: $error');
    }
    if (stackTrace != null) {
      debugPrint('StackTrace: $stackTrace');
    }
  }
}

/// Extension to make it easy for modules to register their logger
extension LoggingServiceRegistration on GetIt {
  /// Register a module-specific logger
  void registerModuleLogger(String moduleName) {
    registerLazySingleton<LoggingService>(
      () => LoggingService.forModule(moduleName),
      instanceName: moduleName,
    );
  }

  /// Get a module-specific logger
  LoggingService getLogger(String moduleName) {
    return get<LoggingService>(instanceName: moduleName);
  }
}
