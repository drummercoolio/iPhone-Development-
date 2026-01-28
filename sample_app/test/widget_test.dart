import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample_app/main.dart';

void main() {
  group('MyApp', () {
    testWidgets('renders HomePage', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.text('iOS Dev on Ubuntu'), findsOneWidget);
      expect(find.text('Welcome to iOS Development!'), findsOneWidget);
    });

    testWidgets('counter increments when FAB is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.text('Button pressed 0 times'), findsOneWidget);
      expect(find.text('Button pressed 1 times'), findsNothing);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      expect(find.text('Button pressed 0 times'), findsNothing);
      expect(find.text('Button pressed 1 times'), findsOneWidget);
    });

    testWidgets('navigates to FeaturesPage', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      await tester.tap(find.text('View Features'));
      await tester.pumpAndSettle();

      expect(find.text('Features'), findsOneWidget);
      expect(find.text('Write Once'), findsOneWidget);
      expect(find.text('Hot Reload'), findsOneWidget);
    });
  });

  group('FeaturesPage', () {
    testWidgets('displays all features', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: FeaturesPage()),
      );

      expect(find.text('Write Once'), findsOneWidget);
      expect(find.text('Run Anywhere'), findsOneWidget);
      expect(find.text('Hot Reload'), findsOneWidget);
      expect(find.text('CI/CD Ready'), findsOneWidget);
      expect(find.text('Production Ready'), findsOneWidget);
    });
  });
}
