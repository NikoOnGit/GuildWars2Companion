import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';

void main() {
  testWidgets('a missing image URL renders no image', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CompanionCachedImage(
          imageUrl: null,
          color: Colors.red,
          iconSize: 24,
          fit: BoxFit.cover,
        ),
      ),
    );

    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('an image can use the default fit', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            final image =
                CompanionCachedImage(
                      imageUrl: 'https://example.invalid/icon.png',
                      color: Colors.red,
                      iconSize: 24,
                      fit: null,
                    ).build(context)
                    as CachedNetworkImage;
            expect(image.fit, isNull);
            return const SizedBox();
          },
        ),
      ),
    );
  });

  testWidgets('a placeholder without a color uses the current theme', (
    tester,
  ) async {
    const image = CompanionCachedImage(
      imageUrl: 'https://example.invalid/icon.png',
      color: null,
      iconSize: 24,
      fit: BoxFit.cover,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            final cachedImage = image.build(context) as CachedNetworkImage;
            return cachedImage.placeholder!(context, cachedImage.imageUrl);
          },
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('image placeholder and error retain their appearance', (
    tester,
  ) async {
    const image = CompanionCachedImage(
      imageUrl: 'https://example.invalid/icon.png',
      color: Colors.red,
      iconSize: 24,
      fit: BoxFit.cover,
      height: 48,
      width: 48,
    );
    late CachedNetworkImage cachedImage;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            cachedImage = image.build(context) as CachedNetworkImage;
            return cachedImage.placeholder!(context, cachedImage.imageUrl);
          },
        ),
      ),
    );

    expect(cachedImage.imageUrl, 'https://example.invalid/icon.png');
    expect(cachedImage.height, 48);
    expect(cachedImage.width, 48);
    expect(cachedImage.fit, BoxFit.cover);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => cachedImage.errorWidget!(
            context,
            cachedImage.imageUrl,
            Exception('image unavailable'),
          ),
        ),
      ),
    );

    final icon = tester.widget<FaIcon>(find.byType(FaIcon));
    expect(icon.icon, FontAwesomeIcons.faceDizzy.data);
    expect(icon.size, 24);
    expect(icon.color, Colors.red);
  });
}
