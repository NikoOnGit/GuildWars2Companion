import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/widgets/second_ticker.dart';

void main() {
  testWidgets('rebuilds each second and stops after disposal', (tester) async {
    var builds = 0;
    await tester.pumpWidget(SecondTicker(builder: (context) {
      builds++;
      return Text('$builds', textDirection: TextDirection.ltr);
    }));

    expect(find.text('1'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(builds, 2);
    expect(find.text('2'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(builds, 3);
    expect(find.text('3'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(builds, 3);
    expect(tester.takeException(), isNull);
  });
}
