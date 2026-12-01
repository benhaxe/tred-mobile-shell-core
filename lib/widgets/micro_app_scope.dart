import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:tred_mobile_shell_core/manager/micro_app_host.dart';

/// Marks a widget subtree as belonging to a micro-app.
///
/// Calls [MicroAppHost.enter] when mounted and [MicroAppHost.exit] when
/// unmounted, keeping the micro-app's DI scope alive for exactly as long as
/// the subtree is in the tree.
class MicroAppScope extends StatefulWidget {
  const MicroAppScope({required this.id, required this.child, super.key});

  final String id;
  final Widget child;

  /// The owning micro-app id for [context], or null when outside any scope.
  static String? maybeIdOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_MicroAppScopeMarker>()?.id;

  @override
  State<MicroAppScope> createState() => _MicroAppScopeState();
}

class _MicroAppScopeState extends State<MicroAppScope> {
  @override
  void initState() {
    super.initState();
    final host = _host;
    if (host != null) unawaited(host.enter(widget.id));
  }

  @override
  void dispose() {
    final host = _host;
    if (host != null) unawaited(host.exit(widget.id));
    super.dispose();
  }

  MicroAppHost? get _host =>
      GetIt.I.isRegistered<MicroAppHost>() ? GetIt.I<MicroAppHost>() : null;

  @override
  Widget build(BuildContext context) =>
      _MicroAppScopeMarker(id: widget.id, child: widget.child);
}

class _MicroAppScopeMarker extends InheritedWidget {
  const _MicroAppScopeMarker({required this.id, required super.child});

  final String id;

  @override
  bool updateShouldNotify(_MicroAppScopeMarker oldWidget) => id != oldWidget.id;
}
