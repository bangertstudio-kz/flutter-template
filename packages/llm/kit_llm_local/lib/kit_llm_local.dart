import 'dart:async';

import 'package:kit_llm/kit_llm.dart';
import 'package:llamadart/llamadart.dart';
import 'package:path_provider/path_provider.dart';

/// [LlmEngine] on the device over llamadart (llama.cpp). The GGUF model at
/// [modelUrl] is downloaded once into the app cache by [prepare].
///
/// Models are large (hundreds of MB to GB): call [prepare] behind a user
/// action, show its progress, and keep a remote engine as the default.
final class LocalLlmEngine implements LlmEngine {
  /// Creates the engine for the GGUF model at [modelUrl].
  LocalLlmEngine({required this.modelUrl, this.contextSize = 2048});

  /// Where the GGUF model is downloaded from.
  final Uri modelUrl;

  /// The context window, in tokens.
  final int contextSize;

  LlamaEngine? _engine;
  Future<void>? _preparing;
  bool _prepared = false;

  /// Downloads (first time) and loads the model. Calls made while it is
  /// running share it, so only the first caller's [onProgress] is used.
  @override
  Future<void> prepare({void Function(double fraction)? onProgress}) {
    final run = _preparing ??= _load(onProgress);
    // Forget a failed run, whatever it threw, so the user can retry.
    unawaited(
      run.then(
        (_) {},
        onError: (Object _) {
          if (_preparing == run) _preparing = null;
        },
      ),
    );
    return run;
  }

  Future<void> _load(void Function(double fraction)? onProgress) async {
    // '/' works on every io platform, Windows included; no dart:io for web.
    final cache = '${(await getApplicationCacheDirectory()).path}/models';
    final engine = _engine ??= LlamaEngine(
      LlamaBackend(),
      modelDownloadManager: DefaultModelDownloadManager.auto(
        cacheDirectory: cache,
      ),
    );
    await engine.setModel(
      LlamaModel(ModelSource.url(modelUrl)),
      params: ModelParams(contextSize: contextSize),
      onProgress: onProgress == null
          ? null
          : (progress) {
              final fraction = progress.fraction;
              if (fraction != null) onProgress(fraction);
            },
    );
    _prepared = true;
  }

  @override
  Stream<String> generate(String prompt, {String? system}) async* {
    final engine = _engine;
    if (!_prepared || engine == null) throw StateError('call prepare() first');
    final chunks = engine.create([
      if (system != null)
        LlamaChatMessage.fromText(role: LlamaChatRole.system, text: system),
      LlamaChatMessage.fromText(role: LlamaChatRole.user, text: prompt),
    ], enableThinking: false);
    await for (final chunk in chunks) {
      final text = chunk.choices.firstOrNull?.delta.content;
      if (text != null && text.isNotEmpty) yield text;
    }
  }

  @override
  Future<void> dispose() async {
    await _engine?.dispose();
    _engine = null;
    _preparing = null;
    _prepared = false;
  }
}
