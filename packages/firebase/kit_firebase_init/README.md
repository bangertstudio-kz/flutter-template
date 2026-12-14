# kit_firebase_init

Initializes Firebase from keys, and tells you whether it worked.

---

## Features 🚀

- **No config files:** keys come from the env, per platform.
- **Safe:** returns false instead of calling Firebase when keys are missing.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_firebase_init:
    path: ../../packages/firebase/kit_firebase_init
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
final firebase = isMobile && firebaseEnv.isComplete && await optional('firebase', () => initFirebase(firebaseEnv), logger: log) == true;
```

---

## Platform setup

none for init. Values: Firebase console → Project settings → each app (Android, iOS).

---

## Removing

1. Delete `packages/firebase/kit_firebase_init`.
2. Drop `kit_firebase_init` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the three Firebase adapters first, then the `firebase` block in `buildAppContainer` and the `FIREBASE_*` keys in `AppEnv` and `env/example.json`. With all four packages gone, the Firebase SDK leaves the build.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
