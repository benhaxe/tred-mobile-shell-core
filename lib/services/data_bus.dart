import 'dart:async';
import 'package:rxdart/rxdart.dart';

/// A service for sharing and managing data across modules in a reactive way.
/// Unlike EventBus which is for fire-and-forget messaging, DataBus maintains
/// persistent state that can be observed and updated.
class DataBus {
  static final DataBus _instance = DataBus._internal();
  factory DataBus() => _instance;
  DataBus._internal();

  final Map<String, dynamic> _data = {};
  final Map<String, StreamController<dynamic>> _controllers = {};

  /// Get a value by key
  T? get<T>(String key) {
    return _data[key] as T?;
  }

  /// Set a value and notify observers
  void set<T>(String key, T value) {
    _data[key] = value;
    _getController(key).add(value);
  }

  /// Update a value using a function and notify observers
  void update<T>(String key, T Function(T?) updater) {
    final currentValue = get<T>(key);
    final newValue = updater(currentValue);
    set(key, newValue);
  }

  /// Remove a value and notify observers with null
  void remove(String key) {
    _data.remove(key);
    _getController(key).add(null);
  }

  /// Check if a key exists
  bool containsKey(String key) {
    return _data.containsKey(key);
  }

  /// Get all keys
  Iterable<String> get keys => _data.keys;

  /// Clear all data
  void clear() {
    final keysToNotify = _data.keys.toList();
    _data.clear();

    for (final key in keysToNotify) {
      _getController(key).add(null);
    }
  }

  /// Listen to changes for a specific key
  Stream<T?> watch<T>(String key) {
    return _getController(key).stream.cast<T?>();
  }

  /// Listen to changes for multiple keys
  Stream<Map<String, dynamic>> watchKeys(List<String> keys) {
    return MergeStream(
      keys.map((key) => watch(key).map((_) => key)),
    ).map((_) => Map.fromEntries(keys.map((key) => MapEntry(key, get(key)))));
  }

  /// Get or create a stream controller for a key
  StreamController<dynamic> _getController(String key) {
    return _controllers.putIfAbsent(
      key,
      () => StreamController<dynamic>.broadcast(),
    );
  }

  /// Dispose all controllers (for testing)
  void dispose() {
    for (final controller in _controllers.values) {
      controller.close();
    }
    _controllers.clear();
    _data.clear();
  }
}
