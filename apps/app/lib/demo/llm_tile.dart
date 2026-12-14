import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:kit_llm/kit_llm.dart';
import 'package:material_ui/material_ui.dart';

/// Asks the remote LLM, or the on-device one (downloading it first).
class LlmTile extends StatelessWidget {
  const LlmTile({super.key});

  @override
  Widget build(BuildContext context) {
    final c = DependencyProvider.of<AppContainer>(context, listen: false);
    Future<void> ask(LlmEngine engine, String name) async {
      final reply = StringBuffer();
      await for (final chunk in engine.generate(
        'Say hello in five words.',
        system: 'Be brief.',
      )) {
        reply.write(chunk);
      }
      c.logger.info('$name: $reply');
    }

    return ListTile(
      title: const Text('kit_llm'),
      subtitle: c.llm == null && c.localLlm == null
          ? const Text('Set LLM_API_KEY or LLM_LOCAL_MODEL_URL')
          : null,
      trailing: Wrap(
        spacing: 8,
        children: [
          if (c.llm case final llm?)
            FilledButton(
              onPressed: () => ask(llm, 'remote'),
              child: const Text('Remote'),
            ),
          if (c.localLlm case final local?)
            FilledButton(
              onPressed: () async {
                await local.load(
                  onProgress: (p) => c.logger.debug('Model download: $p'),
                );
                await ask(local, 'local');
              },
              child: const Text('Local'),
            ),
        ],
      ),
    );
  }
}
