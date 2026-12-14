import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:kit_state/kit_state.dart';
import 'package:material_ui/material_ui.dart';

/// A request that takes half a second and counts how often it ran.
class _DemoRequest extends RequestNotifier<int, Null> {
  _DemoRequest({super.analytics, super.crash});

  int _runs = 0;

  @override
  String? get analyticsEvent => 'demo_request';

  @override
  Future<int> fetch(Null params) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return ++_runs;
  }
}

class StateTile extends StatefulWidget {
  const StateTile({super.key});

  @override
  State<StateTile> createState() => _StateTileState();
}

class _StateTileState extends State<StateTile> {
  late final _DemoRequest _request;

  @override
  void initState() {
    super.initState();
    final c = DependencyProvider.of<AppContainer>(context, listen: false);
    _request = _DemoRequest(analytics: c.analytics, crash: c.crash);
  }

  @override
  void dispose() {
    _request.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _request,
    builder: (context, state, _) => ListTile(
      title: const Text('kit_state'),
      subtitle: Text(switch (state) {
        RequestInitial() => 'RequestNotifier: not run yet',
        RequestLoading(:final data) => 'Loading… (was ${data ?? '-'})',
        RequestSuccess(:final data) => 'Ran $data time(s)',
        RequestError(:final message) => message,
      }),
      trailing: FilledButton(
        onPressed: () => _request.request(null),
        child: const Text('Run'),
      ),
    ),
  );
}
