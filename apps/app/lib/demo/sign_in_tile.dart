import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:kit_auth/kit_auth.dart';
import 'package:material_ui/material_ui.dart';

/// One button per wired sign-in provider; the token prefix goes to the log.
class SignInTile extends StatelessWidget {
  /// Creates the tile.
  const SignInTile({super.key});

  static const _package = 'kit_auth';

  static Future<void> _signIn(BuildContext context, SignInProvider p) async {
    final c = context.services;
    final result = switch (await p.signIn()) {
      SignInSuccess(:final idToken) =>
        'token ${idToken.length > 12 ? '${idToken.substring(0, 12)}…' : idToken}',
      SignInCancelled() => 'cancelled',
      SignInFailed(:final message) => 'failed: $message',
    };
    c.logger.info('${p.id}: $result');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final providers = context.services.signIn;
    return DemoTile(
      package: _package,
      hint: providers.isEmpty ? l.signInMissing : l.signInHint,
      actions: [
        for (final p in providers)
          (label: p.id, run: (context) => _signIn(context, p)),
      ],
    );
  }
}
