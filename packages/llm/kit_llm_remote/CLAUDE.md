# kit_llm_remote — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_llm_remote:
    path: ../../packages/llm/kit_llm_remote  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
RemoteLlmEngine(http: DioHttpClient(baseUrl: env.llmBaseUrl)..addInterceptor(LoggingInterceptor(log)), apiKey: env.llmApiKey, model: env.llmModel)
```

## Rules

- Give it its own `AppHttpClient` (dio or http), never the backend client: auth interceptors would leak tokens to the LLM API.
- Keys: `LLM_BASE_URL`, `LLM_API_KEY`, `LLM_MODEL`. Any OpenAI-compatible endpoint.
- Never ship a real API key in a client app for production: proxy through your backend.
