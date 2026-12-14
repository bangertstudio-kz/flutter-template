/// Peek, the in-app network inspector, for `kit_debug_tools`: a
/// [PeekHttpInterceptor] records every `kit_http` call, [PeekDebugTool] opens
/// the list.
library;

export 'package:peek/peek.dart' show Peek, PeekOptions, PeekRedactionPolicy;

export 'src/peek_debug_tool.dart';
export 'src/peek_http_interceptor.dart';
