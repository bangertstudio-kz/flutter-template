# kit_navigation

Router-agnostic helpers (from attractor): `LocationsScope<T>` hands a feature its "places I can open"
interface, implemented by the app with whatever router it uses (go_router, Navigator 2…), so features
never import the router or each other; `appLink(location, webAppUrl:)` for shareable links;
`NotFoundScreen(onHome:)`.

Native setup: deep links (Associated Domains / intent filters) belong to your router setup.

Remove:
1. Delete `packages/navigation/kit_navigation`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
