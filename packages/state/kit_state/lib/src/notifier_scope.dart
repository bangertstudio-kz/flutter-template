import 'package:flutter/widgets.dart';

/// One app-scoped provider for any notifier:
/// `NotifierScope<XNotifier>(controller: x, child: child)` in `main`, then
/// `NotifierScope.of<XNotifier>(context)` (subscribes, use in `build`) or
/// `.read<XNotifier>(context)` (does not, use in callbacks and `initState`).
class NotifierScope<N extends Listenable> extends InheritedNotifier<N> {
  const NotifierScope({super.key, required N controller, required super.child})
    : super(notifier: controller);

  static N of<N extends Listenable>(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<NotifierScope<N>>();
    assert(scope != null, 'No NotifierScope<$N> found above this widget.');
    return scope!.notifier!;
  }

  static N read<N extends Listenable>(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<NotifierScope<N>>();
    assert(scope != null, 'No NotifierScope<$N> found above this widget.');
    return scope!.notifier!;
  }
}

/// A wrapper that puts a scope (or any widget) around a child.
typedef ScopeWrapper = Widget Function(Widget child);

/// Wraps [child] in every [wrappers] entry - first listed is outermost.
class MultiScope extends StatelessWidget {
  const MultiScope({super.key, required this.wrappers, required this.child});

  final List<ScopeWrapper> wrappers;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      wrappers.reversed.fold(child, (acc, wrap) => wrap(acc));
}
