# kit_llm_local

An on-device model (GGUF via llama.cpp / llamadart) as an `LlmEngine`.

---

## Features 🚀

- **Download once:** the model is cached.
- **Progress:** `prepare(onProgress:)` reports a fraction from 0 to 1.
- **Offline** after the first download.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_llm_local:
    path: ../../packages/llm/kit_llm_local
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
LocalLlmEngine(modelUrl: Uri.parse(env.llmLocalModelUrl))
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_llm`](../../llm/kit_llm). Nothing outside the container names this package.

---

## Platform setup

none for llama.cpp; large models need a device with enough RAM (~2x the file size).

---

## Removing

1. Delete `packages/llm/kit_llm_local`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `localLlm` field and its wiring in `apps/app/lib/di/app_container.dart` and
   `LLM_LOCAL_MODEL_URL` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
