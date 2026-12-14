import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:kit_state/kit_state.dart';
import 'package:material_ui/material_ui.dart';

/// A request that takes half a second and counts how often it ran.
class _DemoRequest extends RequestNotifier<int, Null> {
  _DemoRequest({super.analytics, super.crash, super.failureMessage});

  int _runs = 0;

  @override
  String? get analyticsEvent => 'demo_request';

  @override
  Future<int> fetch(Null params) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return ++_runs;
  }
}

/// A [RequestNotifier] driven by a button: loading, data, error.
class StateTile extends StatefulWidget {
  /// Creates the tile.
  const StateTile({super.key});

  static const _package = 'kit_state';

  @override
  State<StateTile> createState() => _StateTileState();
}

class _StateTileState extends State<StateTile> {
  late final _DemoRequest _request;

  @override
  void initState() {
    super.initState();
    final c = context.services;
    _request = _DemoRequest(
      analytics: c.analytics,
      crash: c.crash,
      // Read at failure time, when the context is mounted.
      failureMessage: (_) => AppLocalizations.of(context).requestFailed,
    );
  }

  @override
  void dispose() {
    _request.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ValueListenableBuilder(
      valueListenable: _request,
      builder: (context, state, _) => ListTile(
        title: const Text(StateTile._package),
        subtitle: Text(switch (state) {
          RequestInitial() => l.stateIdle,
          RequestLoading(:final data) => l.stateLoading('${data ?? '-'}'),
          RequestSuccess(:final data) => l.stateRan(data),
          RequestError(:final message) => message,
        }),
        trailing: FilledButton(
          onPressed: () => _request.request(null),
          child: Text(l.actionRun),
        ),
      ),
    );
  }
}
