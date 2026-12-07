import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/features/tabs/models/tab.dart';
import 'package:guildwars2_companion/features/tabs/widgets/bubble_navigation_bar.dart';

void main() {
  testWidgets('shows the selected tab as a pill and reports selection', (
    tester,
  ) async {
    final selected = <int>[];
    final tabs = [
      TabEntry(const SizedBox(), 'Home', Icons.home, 24, Colors.blue),
      TabEntry(const SizedBox(), 'Settings', Icons.settings, 24, Colors.orange),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: BubbleNavigationBar(
            tabs: tabs,
            currentIndex: 0,
            onTap: selected.add,
          ),
        ),
      ),
    );

    expect(
      tester
          .widget<AnimatedCrossFade>(find.byKey(const Key('Label_Home')))
          .crossFadeState,
      CrossFadeState.showFirst,
    );
    expect(
      tester
          .widget<AnimatedCrossFade>(find.byKey(const Key('Label_Settings')))
          .crossFadeState,
      CrossFadeState.showSecond,
    );
    expect(find.byKey(const Key('Icon_Home_Active')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('Tab_Settings')));
    expect(selected, [1]);
  });

  testWidgets('renders Font Awesome tabs alongside custom icons', (
    tester,
  ) async {
    final tabs = [
      TabEntry.fa(
        const SizedBox(),
        'Home',
        FontAwesomeIcons.home,
        20,
        Colors.red,
      ),
      TabEntry(const SizedBox(), 'Custom', Icons.settings, 24, Colors.blue),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: BubbleNavigationBar(
            tabs: tabs,
            currentIndex: 0,
            onTap: (_) {},
          ),
        ),
      ),
    );
    expect(
      tester.widget<FaIcon>(find.byKey(const Key('Icon_Home_Active'))).icon,
      FontAwesomeIcons.home.data,
    );
    expect(
      tester.widget<Icon>(find.byKey(const Key('Icon_Custom'))).icon,
      Icons.settings,
    );
  });
}
