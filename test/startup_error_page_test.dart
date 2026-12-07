import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/error/pages/error.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('startup errors can be shown without initialized services', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ErrorPage(exception: 'startup failed')),
    );
    expect(
      find.text('There was an error while loading GW2 Companion'),
      findsOneWidget,
    );
    expect(find.text('Copy error log to clipboard'), findsOneWidget);
  });
}
