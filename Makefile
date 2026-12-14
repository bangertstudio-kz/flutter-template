# Every workspace member: apps/* and packages/<concern>/<pkg>.
MEMBERS := $(wildcard apps/*) $(wildcard packages/*/*)

.PHONY: get analyze test format

get:
	flutter pub get

analyze:
	dart analyze --fatal-infos .

format:
	dart format .

# flutter test for Flutter members, dart test for pure Dart ones; only where test/ exists.
test:
	@set -e; for m in $(MEMBERS); do \
	  ls $$m/test/*_test.dart >/dev/null 2>&1 || continue; \
	  echo "== $$m"; \
	  if grep -q 'sdk: flutter' $$m/pubspec.yaml; then (cd $$m && flutter test); \
	  else (cd $$m && dart test); fi; \
	done
