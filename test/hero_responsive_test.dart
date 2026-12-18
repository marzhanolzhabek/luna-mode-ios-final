import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luna_mode_final/widgets/hero_banner.dart';

void main() {
  testWidgets('Local hero scales to phone and desktop, CTA works', (tester) async {
    var taps = 0;
    addTearDown(() async { await tester.binding.setSurfaceSize(null); });
    for (final size in [const Size(320, 640), const Size(1280, 850)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: HeroBanner(onExplore: () => taps++),
        )),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Wear your\nstory.'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      await tester.ensureVisible(find.text('Explore collection'));
      await tester.tap(find.text('Explore collection'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(taps, 2);
  });
}
