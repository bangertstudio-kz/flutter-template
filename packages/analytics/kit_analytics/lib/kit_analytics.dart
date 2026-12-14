/// Product analytics behind one interface: [Analytics], with [MultiAnalytics]
/// to fan out to several providers, and [NoopAnalytics], [LoggerAnalytics]
/// and [MockAnalytics]. Providers live in `kit_analytics_<provider>` packages.
library;

export 'src/analytics.dart';
export 'src/logger_analytics.dart';
export 'src/mock_analytics.dart';
export 'src/multi_analytics.dart';
export 'src/noop_analytics.dart';
