import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/themes/dark.dart';
import 'package:guildwars2_companion/core/themes/light.dart';
import 'package:guildwars2_companion/core/widgets/card.dart';
import 'package:guildwars2_companion/core/widgets/content_elevation.dart';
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

  for (final theme in [lightTheme, darkTheme]) {
    testWidgets('card surfaces use theme colors in ${theme.brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                CompanionInfoCard(title: 'Information', text: 'Details'),
                CompanionCard(
                  backgroundColor: Colors.teal,
                  borderRadius: 20,
                  child: const Text('Custom'),
                ),
              ],
            ),
          ),
        ),
      );
      final cards = tester.widgetList<CompanionCard>(
        find.byType(CompanionCard),
      );
      expect(cards.length, 2);
      final surfaces = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(CompanionCard),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container && widget.decoration is BoxDecoration,
              ),
            ),
          )
          .toList();
      expect((surfaces[0].decoration! as BoxDecoration).color, theme.cardColor);
      expect((surfaces[1].decoration! as BoxDecoration).color, Colors.teal);
      final elevations = tester
          .widgetList<CompanionContentElevation>(
            find.byType(CompanionContentElevation),
          )
          .toList();
      expect(elevations[0].radius, BorderRadius.circular(12));
      expect(elevations[1].radius, BorderRadius.circular(20));
      expect(tester.takeException(), isNull);
    });
  }
}
