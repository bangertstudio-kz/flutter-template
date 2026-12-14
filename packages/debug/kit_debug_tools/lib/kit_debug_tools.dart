/// Debug menu: [DebugOverlay] puts a draggable [DebugButton] over the app;
/// it opens [DebugScreen], a list of [DebugTool]s. Tools live in
/// `kit_debug_<provider>` (Talker logs, Peek network...).
library;

export 'src/debug_button.dart';
export 'src/debug_screen.dart';
export 'src/debug_tool.dart';
export 'src/legacy_material.dart';
