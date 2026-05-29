import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:fidel_translate/main.dart';
import 'package:fidel_translate/presentation/providers/app_provider.dart';

void main() {
  testWidgets('App renders SplashScreen on first launch smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppProvider()..initApp(),
        child: const FidelTranslateApp(),
      ),
    );

    // Verify that the splash screen shows 'FidelTranslate'
    expect(find.text('FidelTranslate'), findsOneWidget);
    expect(find.text('Preparing offline databases...'), findsOneWidget);
  });
}
