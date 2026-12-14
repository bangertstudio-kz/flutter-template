import 'package:flutter_test/flutter_test.dart';
import 'package:kit_debug_talker/kit_debug_talker.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  group('TalkerDebugTool', () {
    testWidgets('opens the Talker log screen', (tester) async {
      final tool = TalkerDebugTool(
        Talker(settings: TalkerSettings(useConsoleLogs: false)),
      );
      await tester.pumpWidget(
        MaterialApp(
          // Talker's screen is built on package:flutter/material.
          localizationsDelegates: flutterMaterialLocalizations,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => tool.open(context),
              child: Text(tool.title),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Logs'));
      await tester.pumpAndSettle();
      expect(find.byType(TalkerScreen), findsOneWidget);
    });
  });
}
