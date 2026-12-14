# kit_firebase_init — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_firebase_init:
    path: ../../packages/firebase/kit_firebase_init  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
final firebase = isMobile && firebaseEnv.isComplete && await optional('firebase', () => initFirebase(firebaseEnv), logger: log) == true;
```

## Rules

- Pass `firebase` to the Firebase adapters (`if (firebase) const FirebaseCrashReporter()` ...): none may be used without it: their first call reads the Firebase instance.
- Keys: `FIREBASE_*` (per platform). Returns false without calling Firebase when incomplete.
