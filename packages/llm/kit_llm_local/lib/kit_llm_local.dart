import 'package:kit_llm/kit_llm.dart';
import 'package:llamadart/llamadart.dart';
import 'package:path_provider/path_provider.dart';

/// [LlmEngine] on the device over llamadart (llama.cpp). The GGUF model at
/// [modelUrl] is downloaded once into the app cache on the first [load].
///
/// Models are large (hundreds of MB to GB): call [load] behind a user action,
/// show [onProgress], and keep a remote engine as the default.
class LocalLlmEngine implements LlmEngine {
  LocalLlmEngine({required this.modelUrl, this.contextSize = 2048});

  final Uri modelUrl;
  final int contextSize;

  LlamaEngine? _engine;
  Future<void>? _loading;

  /// Downloads (first time) and loads the model. Safe to call repeatedly.
  Future<void> load({ModelDownloadProgressCallback? onProgress}) =>
      _loading ??= _load(onProgress).catchError((Object e) {
        _loading = null; // let the user retry
        throw e;
      });

  Future<void> _load(ModelDownloadProgressCallback? onProgress) async {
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
      onProgress: onProgress,
    );
  }

  @override
  Stream<String> generate(String prompt, {String? system}) async* {
    await load();
    final chunks = _engine!.create([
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
    _loading = null;
  }
}
