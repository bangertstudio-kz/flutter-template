# kit_socket

`SocketService.connect(Uri)` → `SocketConnection` (`messages`, `send`, `close`), with
`WebSocketService` (web_socket_channel, all platforms) and `MockSocketService`.

Native setup: none.

Remove:
1. Delete `packages/socket/kit_socket`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `socket` field in `apps/app/lib/di/app_container.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
