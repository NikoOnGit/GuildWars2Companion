import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/themes/dark.dart';
import 'package:guildwars2_companion/core/themes/light.dart';
import 'package:guildwars2_companion/core/widgets/animated_elevation.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/expandable_card.dart';

void main() {
  for (final theme in [lightTheme, darkTheme]) {
    testWidgets(
      'rounded buttons and expandable cards in ${theme.brightness.name}',
      (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: [
                  CompanionButton(
                    title: 'Enabled',
                    color: Colors.teal,
                    onTap: () => taps++,
                  ),
                  CompanionButton(title: 'Disabled', color: Colors.teal),
                  CompanionExpandableCard(
                    title: 'Expand',
                    background: Colors.teal,
                    child: const Text('Expanded content'),
                  ),
                ],
              ),
            ),
          ),
        );

        final wrappers = tester.widgetList<CompanionAnimatedElevation>(
          find.byType(CompanionAnimatedElevation),
        );
        expect(wrappers.length, 3);
        for (final wrapper in wrappers) {
          expect(wrapper.borderRadius, BorderRadius.circular(12));
        }

        if (theme.brightness == Brightness.light) {
          final surfaces = tester.widgetList<Material>(
            find.descendant(
              of: find.byType(CompanionAnimatedElevation),
              matching: find.byWidgetPredicate(
                (widget) => widget is Material && widget.elevation == 2,
              ),
            ),
          );
          expect(surfaces.length, 3);
          for (final surface in surfaces) {
            expect(surface.borderRadius, BorderRadius.circular(12));
          }
        }

        await tester.tap(find.text('Enabled'));
        await tester.pumpAndSettle();
        expect(taps, 1);
        await tester.tap(find.text('Disabled'));
        await tester.pumpAndSettle();
        expect(taps, 1);
        await tester.tap(find.text('Expand'));
        await tester.pumpAndSettle();
        expect(find.text('Expanded content'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
