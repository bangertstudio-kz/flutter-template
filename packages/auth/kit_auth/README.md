# kit_auth

`SignInProvider` (`id`, `signIn()` → `SignInSuccess(idToken, authorizationCode, email, name)` |
`SignInCancelled` | `SignInFailed`, `signOut()`). Providers: `kit_auth_apple`, `kit_auth_google`.
Sign-in only: sending the id token to your backend, storing your session and adding it to HTTP
requests (an `HttpInterceptor` in `kit_http`) stay in your app.

Native setup: none here (see the providers).

Remove (only with both providers):
1. Delete `packages/auth/`.
2. Drop the three packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `signIn` field in `apps/app/lib/di/app_container.dart` and the `GOOGLE_*` keys in
   `AppEnv` / `env/example.json`.
4. Delete `apps/app/lib/demo/sign_in_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
