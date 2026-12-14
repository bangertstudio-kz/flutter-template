import 'package:kit_debug_tools/src/debug_screen.dart';
import 'package:kit_debug_tools/src/debug_tool.dart';
import 'package:material_ui/material_ui.dart';

/// Puts a [DebugButton] over [child] when there are [tools]; otherwise
/// [child] alone. Meant for `MaterialApp.builder`, so the button floats over
/// every screen:
///
/// ```dart
/// MaterialApp(
///   navigatorKey: key,
///   builder: (context, child) =>
///       DebugOverlay(tools: tools, navigatorKey: key, child: child!),
/// )
/// ```
class DebugOverlay extends StatelessWidget {
  /// Creates the overlay; no button when [tools] is empty.
  const DebugOverlay({
    required this.tools,
    required this.navigatorKey,
    required this.child,
    super.key,
  });

  /// The rows of the debug screen; empty means no button.
  final List<DebugTool> tools;

  /// The app's navigator, which the debug screen is pushed onto.
  final GlobalKey<NavigatorState> navigatorKey;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) => tools.isEmpty
      ? child
      : Stack(
          children: [
            child,
            DebugButton(tools: tools, navigatorKey: navigatorKey),
          ],
        );
}

/// A button floating over every screen that opens the [DebugScreen].
///
/// Draggable, so it never covers the control a reader is reaching for. The
/// position is not remembered: it starts in the same corner every launch.
/// A direct child of a [Stack]: it builds a [Positioned].
class DebugButton extends StatefulWidget {
  /// Creates the button for [tools].
  const DebugButton({
    required this.tools,
    required this.navigatorKey,
    super.key,
  });

  /// The rows of the debug screen.
  final List<DebugTool> tools;

  /// The navigator the debug screen is pushed onto, passed in because this
  /// widget sits above it.
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<DebugButton> createState() => _DebugButtonState();
}

class _DebugButtonState extends State<DebugButton> {
  static const _size = 44.0;

  /// Kept from the edges, clear of the notch and the home indicator.
  static const _margin = 8.0;

  /// The button's top-left corner; null until a screen size is known.
  Offset? _at;

  /// The button floats over the debug screen too: without this, tapping it
  /// again would push a second copy.
  bool _showing = false;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bounds = _bounds(media);
    // Clamped on every build: a rotation or a keyboard can move the edges.
    final at = _clamp(_at ?? _initial(bounds), bounds);
    final colors = Theme.of(context).colorScheme;
    return Positioned(
      left: at.dx,
      top: at.dy,
      child: GestureDetector(
        onTap: _open,
        onPanUpdate: (d) => setState(() => _at = _clamp(at + d.delta, bounds)),
        child: Material(
          // Above the app: its own surface and shadow.
          elevation: 6,
          color: colors.secondaryContainer,
          shape: const CircleBorder(),
          child: SizedBox(
            width: _size,
            height: _size,
            child: Icon(
              Icons.bug_report_outlined,
              size: 22,
              color: colors.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open() async {
    final navigator = widget.navigatorKey.currentState;
    if (_showing || navigator == null) return;
    _showing = true;
    try {
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => DebugScreen(tools: widget.tools),
        ),
      );
    } finally {
      _showing = false;
    }
  }

  /// Where the corner may sit: the screen, less insets and the button.
  Rect _bounds(MediaQueryData media) => Rect.fromLTRB(
    media.padding.left + _margin,
    media.padding.top + _margin,
    media.size.width - media.padding.right - _margin - _size,
    media.size.height - media.padding.bottom - _margin - _size,
  );

  /// Bottom right, two thirds down: clear of app bar actions and bottom nav.
  Offset _initial(Rect bounds) =>
      Offset(bounds.right, bounds.top + bounds.height * 2 / 3);

  /// A tiny window can invert the rectangle; clamp would throw on it.
  Offset _clamp(Offset at, Rect bounds) => Offset(
    at.dx.clamp(
      bounds.left,
      bounds.right < bounds.left ? bounds.left : bounds.right,
    ),
    at.dy.clamp(
      bounds.top,
      bounds.bottom < bounds.top ? bounds.top : bounds.bottom,
    ),
  );
}
