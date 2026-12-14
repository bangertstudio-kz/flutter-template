# kit_llm — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_llm:
    path: ../../packages/llm/kit_llm  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
llm: RemoteLlmEngine(...)  // LlmEngine?, null when no key
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final llm = c.llm;
if (llm != null) {
  await llm.prepare(onProgress: (f) => setState(() => progress = f));  // a local model downloads here
  final buffer = StringBuffer();
  await for (final chunk in llm.generate('Summarize: $text', system: 'Be brief')) {
    buffer.write(chunk);  // update UI per chunk
  }
}
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `c.llm` / `c.localLlm` may be null: hide the feature then.
- Cancel the stream subscription when the screen closes.
