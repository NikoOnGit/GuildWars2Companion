import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/widgets/skill_card.dart';
import 'package:guildwars2_companion/features/build/widgets/specialization_card.dart';

void main() {
  testWidgets('empty selections are represented without fake skills', (
    tester,
  ) async {
    final build = Build.fromJson({
      'name': 'Partial',
      'profession': 'Guardian',
      'specializations': [
        {
          'id': null,
          'traits': [null, null, null],
        },
      ],
      'skills': {
        'heal': null,
        'utilities': [null, null, null],
        'elite': null,
      },
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                BuildSkillCard(characterBuild: build),
                BuildSpecializationCard(characterBuild: build),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('Specializations'), findsOneWidget);
    expect(find.text('Skills'), findsOneWidget);
    expect(find.text('No specialization selected'), findsOneWidget);
    expect(find.bySemanticsLabel('No skill selected'), findsNWidgets(5));
  });
}
