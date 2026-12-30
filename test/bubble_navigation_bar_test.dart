import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/features/tabs/models/tab.dart';
import 'package:guildwars2_companion/features/tabs/widgets/bubble_navigation_bar.dart';

void main() {
  testWidgets('uses localized labels while retaining stable tab keys', (
    tester,
  ) async {
    final tabs = [
      TabEntry(const SizedBox(), 'Home', Icons.home, 24, Colors.blue),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: BubbleNavigationBar(
            tabs: tabs,
            currentIndex: 0,
            onTap: (_) {},
            localizeTitle: (_) => 'Accueil',
          ),
        ),
      ),
    );
    expect(find.text('Accueil'), findsOneWidget);
    expect(find.byKey(const ValueKey('Tab_Home')), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(InkWell)).label,
      contains('Accueil'),
    );
  });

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

  testWidgets('keeps tab controls above changing bottom system insets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final selected = <int>[];
    final tabs = [
      TabEntry(const SizedBox(), 'Home', Icons.home, 24, Colors.blue),
      TabEntry(const SizedBox(), 'Settings', Icons.settings, 24, Colors.orange),
    ];

    for (final inset in [0.0, 24.0, 48.0]) {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: EdgeInsets.only(bottom: inset),
              viewPadding: EdgeInsets.only(bottom: inset),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: const SizedBox.expand(key: Key('body')),
            bottomNavigationBar: BubbleNavigationBar(
              tabs: tabs,
              currentIndex: 0,
              onTap: selected.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final tab = find.byKey(const ValueKey('Tab_Settings'));
      expect(tester.getBottomLeft(tab).dy, lessThanOrEqualTo(640 - inset));
      expect(
        tester.getTopLeft(tab).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byKey(const Key('body'))).dy,
        ),
      );
      await tester.tap(tab);
      expect(selected.last, 1);
      expect(tester.takeException(), isNull);
    }
  });
}
