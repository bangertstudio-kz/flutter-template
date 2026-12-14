# kit_debug_peek

The "Network" row of the debug menu: every HTTP call of the app in Peek, with headers, bodies, timings and export as cURL or HAR.

---

## Features 🚀

- **Any HTTP provider:** fed by a `kit_http` interceptor, so it works with dio, package:http or anything else.
- **Sees what the app sees:** a 401 that a token refresh fixes is still shown as a failure, and the retry as a call of its own.
- **Secrets masked:** `PeekRedactionPolicy` hides tokens before anything is shared.
- **Never breaks a request:** a mapping error goes to Peek, not to the caller.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_debug_peek:
    path: ../../packages/debug/kit_debug_peek
```

Install:

```bash
make get
```

It is a tool for [`kit_debug_tools`](../kit_debug_tools), so add that one too.

---

## Usage

### Step 1: Connect it

```dart
final peek = debugOn ? Peek(options: const PeekOptions(redaction: PeekRedactionPolicy())) : null;
// on every AppHttpClient, last:
if (peek != null) client.addInterceptor(PeekHttpInterceptor(peek, baseUrl: baseUrl));
// in debugTools:
if (peek != null) PeekDebugTool(peek),
```

---

## Removing

1. Remove `peek`, the `PeekHttpInterceptor` lines and `PeekDebugTool` from `apps/app/lib/di/app_container.dart`.
2. Delete `packages/debug/kit_debug_peek`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then run `make get && make analyze`.
