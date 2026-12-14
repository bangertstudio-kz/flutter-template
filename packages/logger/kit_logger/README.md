# kit_logger

`AppLogger` interface (debug / info / warning / error, optional `LogChannel`) with
`TalkerAppLogger`, `NoopAppLogger` and `MockAppLogger`.

Native setup: none.

Remove: almost every package logs through this, so remove it last.
1. Delete `packages/logger/kit_logger`.
2. Drop it from the root `pubspec.yaml` `workspace:` list and every dependent pubspec.
3. Replace `AppLogger` uses in `apps/app`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
