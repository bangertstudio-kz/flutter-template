# kit_debug_peek — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_debug_peek:
    path: ../../packages/debug/kit_debug_peek  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
final peek = debugOn ? Peek(options: const PeekOptions(redaction: PeekRedactionPolicy())) : null;
// on every AppHttpClient, last:
if (peek != null) client.addInterceptor(PeekHttpInterceptor(peek, baseUrl: baseUrl));
// in debugTools:
if (peek != null) PeekDebugTool(peek),
```

## Rules

- Add `PeekHttpInterceptor` last on every client (backend, LLM...) so it records the final headers.
- Keep `PeekRedactionPolicy`: calls can be exported off the phone.
- Only when `debugOn`: `peek` is null in prod and no interceptor is added.
