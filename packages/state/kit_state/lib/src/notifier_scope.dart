import 'package:flutter/widgets.dart';

/// Provides a notifier of type [N] to the widgets below.
///
/// `NotifierScope<XNotifier>(notifier: x, child: child)` above, then
/// [NotifierScope.of] in `build` (rebuilds on change) or [NotifierScope.read]
/// in callbacks and `initState` (does not).
class NotifierScope<N extends Listenable> extends InheritedNotifier<N> {
  /// Provides [notifier] to [child] and its descendants.
  const NotifierScope({
    super.key,
    required N super.notifier,
    required super.child,
  });

  /// The nearest [N] above [context]; rebuilds the caller when it notifies.
  static N of<N extends Listenable>(BuildContext context) =>
      _notifier(context.dependOnInheritedWidgetOfExactType<NotifierScope<N>>());

  /// The nearest [N] above [context], without subscribing to it.
  static N read<N extends Listenable>(BuildContext context) =>
      _notifier(context.getInheritedWidgetOfExactType<NotifierScope<N>>());

  static N _notifier<N extends Listenable>(NotifierScope<N>? scope) {
    assert(scope != null, 'No NotifierScope<$N> found above this widget.');
    return scope!.notifier!;
  }
}

/// Wraps a child in a scope (or any widget).
typedef ScopeWrapper = Widget Function(Widget child);

/// Wraps [child] in every one of [wrappers]; the first is outermost.
class MultiScope extends StatelessWidget {
  /// Creates the nest of [wrappers] around [child].
  const MultiScope({super.key, required this.wrappers, required this.child});

  /// The wrappers, outermost first.
  final List<ScopeWrapper> wrappers;

  /// The widget inside every wrapper.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      wrappers.reversed.fold(child, (inner, wrap) => wrap(inner));
}
