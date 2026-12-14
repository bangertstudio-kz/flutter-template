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

- `await localLlm.load(onProgress: ...)` downloads (once, cached) and loads the GGUF model; `generate` calls it too.
- Large download: ask the user first. Not on web.
- `dispose()` frees native memory.
