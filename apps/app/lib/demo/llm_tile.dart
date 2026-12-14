import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:kit_llm/kit_llm.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:material_ui/material_ui.dart';

/// Asks the remote LLM, or the on-device one (downloading it first).
class LlmTile extends StatelessWidget {
  /// Creates the tile.
  const LlmTile({super.key});

  static const _package = 'kit_llm';

  /// Prepares [engine] (downloads an on-device model once) and logs a reply.
  static Future<void> _ask(Logger log, LlmEngine engine, String name) async {
    await engine.prepare(
      onProgress: (f) => log.debug('$name: ${(f * 100).round()}%'),
    );
    final reply = StringBuffer();
    await for (final chunk in engine.generate(
      'Say hello in five words.',
      system: 'Be brief.',
    )) {
      reply.write(chunk);
    }
    log.info('$name: $reply');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.services;
    return DemoTile(
      package: _package,
      hint: c.llm == null && c.localLlm == null ? l.llmMissing : l.llmHint,
      actions: [
        if (c.llm case final llm?)
          (label: l.actionRemote, run: (_) => _ask(c.logger, llm, 'remote')),
        if (c.localLlm case final local?)
          (label: l.actionLocal, run: (_) => _ask(c.logger, local, 'local')),
      ],
    );
  }
}
