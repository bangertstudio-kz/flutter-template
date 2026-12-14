/// LLM: [LlmEngine] interface. Engines: kit_llm_remote, kit_llm_local.
library;

/// Something that answers a prompt, token by token.
abstract interface class LlmEngine {
  /// The reply to [prompt], streamed as text chunks. [system] sets the tone.
  Stream<String> generate(String prompt, {String? system});

  Future<void> dispose();
}
