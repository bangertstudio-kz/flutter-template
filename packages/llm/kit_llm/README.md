# kit_llm

`LlmEngine`: `generate(prompt, system:)` → `Stream<String>` of text chunks, `dispose()`.
Engines: `kit_llm_remote` (any OpenAI-compatible API) and `kit_llm_local` (on-device llama.cpp).

Native setup: none here.

Remove (only with both engines):
1. Delete `packages/llm/`.
2. Drop the three packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `llm` / `localLlm` fields in `apps/app/lib/di/app_container.dart` and the `LLM_*` keys
   in `AppEnv` / `env/example.json`.
4. Delete `apps/app/lib/demo/llm_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
