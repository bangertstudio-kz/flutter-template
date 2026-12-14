import 'package:app/di/app_container.dart';
import 'package:material_ui/material_ui.dart';

/// One button of a [DemoTile]: its label and what it does.
typedef DemoAction = ({
  String label,
  Future<void> Function(BuildContext context) run,
});

/// A row for one package: its name, a line on what the buttons do, and the
/// buttons. While an action runs the buttons are off; a failing action is
/// logged as a warning (a demo failing is not a crash).
class DemoTile extends StatefulWidget {
  /// A row titled with the package name [package].
  const DemoTile({
    super.key,
    required this.package,
    required this.hint,
    this.actions = const [],
  });

  /// The package the row shows, e.g. `kit_http`.
  final String package;

  /// What the buttons do, or why there are none.
  final String hint;

  /// The buttons, left to right.
  final List<DemoAction> actions;

  @override
  State<DemoTile> createState() => _DemoTileState();
}

class _DemoTileState extends State<DemoTile> {
  var _busy = false;

  Future<void> _run(DemoAction action) async {
    final log = context.services.logger;
    setState(() => _busy = true);
    try {
      await action.run(context);
    } on Object catch (e) {
      log.warning('${widget.package}: ${action.label} failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DemoTile(:package, :hint, :actions) = widget;
    return ListTile(
      title: Text(package),
      subtitle: Text(hint),
      trailing: Wrap(
        spacing: 8,
        children: [
          for (final action in actions)
            FilledButton(
              onPressed: _busy ? null : () => _run(action),
              child: _Label(action),
            ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.action);

  final DemoAction action;

  @override
  Widget build(BuildContext context) {
    final (:label, run: _) = action;
    return Text(label);
  }
}
