# kit_llm_remote

Any OpenAI-compatible chat API as an `LlmEngine`: OpenAI, OpenRouter, Groq, Gemini, Anthropic's compatible endpoint, a local llama.cpp server.

---

## Features 🚀

- **Streams** server-sent events through `kit_http` (dio or http, your choice).
- **Errors with the body:** `RemoteLlmException(status, body)`.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_llm_remote:
    path: ../../packages/llm/kit_llm_remote
```

Install:

```bash
make get
```

It implements the interface from [`kit_llm`](../../llm/kit_llm), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
RemoteLlmEngine(http: DioHttpClient(baseUrl: env.llmBaseUrl)..addInterceptor(LoggingInterceptor(log)), apiKey: env.llmApiKey, model: env.llmModel)
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_llm`](../../llm/kit_llm). Nothing outside the container names this package.

---

## Removing

1. Delete `packages/llm/kit_llm_remote`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `llm:` wiring in `apps/app/lib/di/app_container.dart` and `LLM_BASE_URL` / `LLM_API_KEY` /
   `LLM_MODEL` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
