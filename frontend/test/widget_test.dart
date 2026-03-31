import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:housinghub/main.dart';
import 'package:housinghub/services/auth_provider.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: const HousingHubApp(),
      ),
    );

    // Just verify the app renders without crashing
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
