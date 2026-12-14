# kit_http_http

package:http as the `AppHttpClient` of `kit_http`.

---

## Features 🚀

- **One line to swap:** with `kit_http_dio`.
- **Small:** no extra dependencies beyond package:http.
- **Errors mapped:** timeouts, connection errors and bad statuses become `HttpFailure`.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_http_http:
    path: ../../packages/http/kit_http_http
```

Install:

```bash
make get
```

It implements the interface from [`kit_http`](../../http/kit_http), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
http: w.observed(env.apiBaseUrl, (url) => HttpHttpClient(baseUrl: url)),  // adds LoggingInterceptor (+ Peek in debug)
// options: HttpHttpClient(baseUrl: ..., headers: {'x-app': 'demo'}, timeout: const Duration(seconds: 30))
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_http`](../../http/kit_http). Nothing outside the container names this package.

---

## Removing

1. Replace (or delete) the `HttpHttpClient` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/http/kit_http_http`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
