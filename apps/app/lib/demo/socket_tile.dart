import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Sends one message to `SOCKET_URL` and logs the first answer.
class SocketTile extends StatelessWidget {
  /// Creates the tile.
  const SocketTile({super.key});

  static const _package = 'kit_socket';

  static Future<void> _echo(BuildContext context, Uri url) async {
    final c = context.services;
    final connection = await c.socket.connect(url);
    try {
      connection.send('hello');
      final answer = await connection.messages.first.timeout(
        const Duration(seconds: 10),
      );
      c.logger.info('Socket: $answer');
    } finally {
      await connection.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final url = context.services.socketUrl;
    return DemoTile(
      package: _package,
      hint: url == null ? l.socketMissing : l.socketHint,
      actions: [
        if (url != null)
          (label: l.actionSend, run: (context) => _echo(context, url)),
      ],
    );
  }
}
