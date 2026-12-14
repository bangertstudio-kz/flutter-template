# kit_llm_remote

`RemoteLlm(http:, apiKey:, model:)` for `kit_llm`: POST `/chat/completions` through any
`AppHttpClient` (`kit_http_dio`, `kit_http_http`…) whose base URL is the API's, with
`stream: true`, parsed as server-sent events (empty `choices` chunks skipped); a non-200 throws `RemoteLlmException(statusCode, body)`.
Works with OpenAI, OpenRouter, Groq, Gemini's and Anthropic's OpenAI-compatible endpoints, and a local
llama.cpp / Ollama server. Wired when `LLM_API_KEY` is set (`LLM_BASE_URL`, `LLM_MODEL`).

A key compiled into an app can be extracted: in production point `LLM_BASE_URL` at your own proxy.

Native setup: none.

Remove:
1. Delete `packages/llm/kit_llm_remote`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `llm:` wiring in `apps/app/lib/di/app_container.dart` and `LLM_BASE_URL` / `LLM_API_KEY` /
   `LLM_MODEL` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_llm_remote:
    path: ../../packages/llm/kit_llm_remote
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
RemoteLlm(http: DioHttpClient(baseUrl: env.llmBaseUrl)..addInterceptor(LoggingInterceptor(log)), apiKey: env.llmApiKey, model: env.llmModel)
```

Rules:

- Give it its own `AppHttpClient` (dio or http), never the backend client: auth interceptors would leak tokens to the LLM API.
- Keys: `LLM_BASE_URL`, `LLM_API_KEY`, `LLM_MODEL`. Any OpenAI-compatible endpoint.
- Never ship a real API key in a client app for production: proxy through your backend.
