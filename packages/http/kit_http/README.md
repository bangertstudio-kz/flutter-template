# kit_http

HTTP for your backend behind one interface, with interceptors and typed failures. Swap dio for package:http (or anything else) without touching a single repository.

---

## Features 🚀

- **Verbs and more:** `get`, `post`, `put`, `patch`, `delete` with the same options (headers, query, response type, accepted statuses), multipart uploads, streamed responses (SSE, downloads).
- **Interceptors:** add headers on the way out, retry on the way back (token refresh).
- **One failure type:** every error is an `HttpFailure` with a `kind`, a status and the backend's error envelope.
- **Logging and tests:** `LoggingInterceptor`, `MockHttpClient`.
- **Write a provider in one method:** extend `InterceptedHttpClient`, implement `transport`.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_http:
    path: ../../packages/http/kit_http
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
http: observed(DioHttpClient(baseUrl: env.apiBaseUrl), env.apiBaseUrl),  // observed() adds LoggingInterceptor
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
try {
  final res = await c.http.get<Map<String, Object?>>('/me');
  final me = res.data!;
  await c.http.post<void>('/items', data: {'title': 'x'});
} on HttpFailure catch (f) {
  // f.kind (timeout, connection, badResponse...), f.statusCode, f.code / f.message from the backend envelope
}
// Per-call headers, other body types:
await c.http.post<void>('/avatar', headers: {'x-trace': id}, data: HttpMultipart(
  files: [HttpBytesFile('avatar', bytes, filename: 'me.jpg')]));
// Streaming (SSE, downloads):
final res = await c.http.get<Stream<List<int>>>('/events',
  responseType: HttpResponseType.stream, acceptStatus: (_) => true);
```

---

## Removing

`kit_llm_remote` uses it: remove that first.

1. Delete `packages/http/kit_http` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `http` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
