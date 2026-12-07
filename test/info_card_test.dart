import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/widgets/info_card.dart';

void main() {
  testWidgets('renders text and child only when provided', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              CompanionInfoCard(title: 'Text card', text: 'Description'),
              CompanionInfoCard(
                title: 'Child card',
                child: const Text('Content'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
