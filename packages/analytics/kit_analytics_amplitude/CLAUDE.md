# kit_analytics_amplitude — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_analytics_amplitude:
    path: ../../packages/analytics/kit_analytics_amplitude  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
?w.wire('AmplitudeAnalytics', () => AmplitudeAnalytics(apiKey: env.amplitudeKey), key: env.amplitudeKey),  // inside MultiAnalytics([...])
```

## Rules

- Key: `AMPLITUDE_KEY` (`AppEnv.amplitudeKey`, `env/*.json`). Empty key = skipped with a warning.
- Constructing it starts the SDK; `logout()` calls Amplitude `reset()` (new anonymous device id).
- Never call it directly: use `c.analytics` (`Analytics`).
