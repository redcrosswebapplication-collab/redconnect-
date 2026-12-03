import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redcross_connect/widgets/brand.dart';

/// Renders [AppLogo] to guard the bundled logo artwork.
void main() {
  testWidgets('logo golden', (tester) async {
    final logo =
        await rootBundle.load('assets/images/redcross_connect_logo.png');
    expect(logo.lengthInBytes, greaterThan(0));
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: Color(0xFFB71118),
          child: Center(child: AppLogo(size: 480)),
        ),
      ),
    );
    await tester.runAsync(() => precacheImage(
          const AssetImage('assets/images/redcross_connect_logo.png'),
          tester.element(find.byType(Image)),
        ));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Image),
      matchesGoldenFile('goldens/logo.png'),
    );
  });
}
