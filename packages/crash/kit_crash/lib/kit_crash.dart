/// Crash reporting behind one interface: [CrashReporter], with
/// [MultiCrashReporter] to fan out to several providers, and
/// [NoopCrashReporter], [LoggerCrashReporter] and [MockCrashReporter].
/// Providers live in `kit_crash_<provider>` packages.
library;

export 'src/crash_reporter.dart';
export 'src/logger_crash_reporter.dart';
export 'src/mock_crash_reporter.dart';
export 'src/multi_crash_reporter.dart';
export 'src/noop_crash_reporter.dart';
