# kit_llm_local — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_llm_local:
    path: ../../packages/llm/kit_llm_local  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
LocalLlmEngine(modelUrl: Uri.parse(env.llmLocalModelUrl))
```

## Rules

- `await localLlm.prepare(onProgress: (f) => ...)` downloads (once, cached) and loads the GGUF model; `generate` before it fails with `StateError`.
- Only the first caller's `onProgress` is used while a `prepare` is running.
- Large download: ask the user first. Not on web.
- `dispose()` frees native memory.
