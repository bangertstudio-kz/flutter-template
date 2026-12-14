# kit_llm_local

`LocalLlm(modelUrl:, contextSize:)` for `kit_llm` over llamadart (llama.cpp): `load(onProgress:)`
downloads the GGUF once into the app cache and loads it; `generate` streams the chat reply.
Wired when `LLM_LOCAL_MODEL_URL` is set; never on web. Models are large: load behind a user action.

Native setup: none for llama.cpp; large models need a device with enough RAM (~2x the file size).

Remove:
1. Delete `packages/llm/kit_llm_local`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `localLlm` field and its wiring in `apps/app/lib/di/app_container.dart` and
   `LLM_LOCAL_MODEL_URL` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_llm_local:
    path: ../../packages/llm/kit_llm_local
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
LocalLlm(modelUrl: Uri.parse(env.llmLocalModelUrl))
```

Rules:

- `await localLlm.load(onProgress: ...)` downloads (once, cached) and loads the GGUF model; `generate` calls it too.
- Large download: ask the user first. Not on web.
- `dispose()` frees native memory.
