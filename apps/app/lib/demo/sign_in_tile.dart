import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:kit_auth/kit_auth.dart';
import 'package:material_ui/material_ui.dart';

/// One button per wired sign-in provider; the id token prefix goes to the log.
class SignInTile extends StatelessWidget {
  const SignInTile({super.key});

  @override
  Widget build(BuildContext context) {
    final c = DependencyProvider.of<AppContainer>(context, listen: false);
    return ListTile(
      title: const Text('kit_auth'),
      subtitle: c.signIn.isEmpty
          ? const Text('No provider wired (see GOOGLE_SERVER_CLIENT_ID)')
          : null,
      trailing: Wrap(
        spacing: 8,
        children: [
          for (final p in c.signIn)
            FilledButton(
              onPressed: () async {
                final r = await p.signIn();
                c.logger.info(
                  '${p.id}: ${switch (r) {
                    SignInSuccess(:final idToken) => 'token ${idToken.substring(0, 12)}…',
                    SignInCancelled() => 'cancelled',
                    SignInFailed(:final message) => 'failed: $message',
                  }}',
                );
              },
              child: Text(p.id),
            ),
        ],
      ),
    );
  }
}
