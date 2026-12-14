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

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_llm:
    path: ../../packages/llm/kit_llm
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
llm: RemoteLlm(...)  // LlmEngine?, null when no key
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final llm = c.llm;
if (llm != null) {
  final buffer = StringBuffer();
  await for (final chunk in llm.generate('Summarize: $text', system: 'Be brief')) {
    buffer.write(chunk);  // update UI per chunk
  }
}
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `c.llm` / `c.localLlm` may be null: hide the feature then.
- Cancel the stream subscription when the screen closes.
