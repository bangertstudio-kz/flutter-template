# kit_llm

Text generation behind one interface: a stream of text chunks, local or remote.

---

## Features 🚀

- **Streaming:** show the answer as it is written.
- **Any engine:** remote API or an on-device model.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_llm:
    path: ../../packages/llm/kit_llm
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
llm: RemoteLlmEngine(...)  // LlmEngine?, null when no key
```

### Step 2: Use it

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

---

## Removing

1. Delete `packages/llm/`.
2. Drop the three packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `llm` / `localLlm` fields in `apps/app/lib/di/app_container.dart` and the `LLM_*` keys
   in `AppEnv` / `env/example.json`.
4. Delete `apps/app/lib/demo/llm_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
