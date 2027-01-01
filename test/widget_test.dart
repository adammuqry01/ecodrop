import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ecodrop/main.dart';
import 'package:ecodrop/providers/app_provider.dart';

void main() {
  testWidgets('EcoDrop app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppProvider()),
        ],
        child: const EcoDropApp(),
      ),
    );

    // Verify splash screen or initial UI
    expect(find.text('EcoDrop'), findsOneWidget);
  });
}
