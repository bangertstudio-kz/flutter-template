/// LLM: the [LlmEngine] interface. Engines live in kit_llm_remote and
/// kit_llm_local.
library;

/// Something that answers a prompt, token by token.
abstract interface class LlmEngine {
  /// Gets the engine ready to answer: a local engine downloads (first time)
  /// and loads its model, reporting [onProgress] as a fraction from 0 to 1;
  /// a remote engine has nothing to do. Safe to call repeatedly.
  ///
  /// Throws when the download or load fails; call it again to retry.
  Future<void> prepare({void Function(double fraction)? onProgress});

  /// Streams the reply to [prompt] as text chunks. [system] is the system
  /// prompt: instructions that set the assistant's role and tone.
  ///
  /// The stream fails with a [StateError] when the engine needs [prepare]
  /// and it has not completed, and with the engine's own exception when
  /// generation fails.
  Stream<String> generate(String prompt, {String? system});

  /// Releases what the engine holds (a local model's native memory); call
  /// [prepare] again before the next [generate].
  Future<void> dispose();
}
