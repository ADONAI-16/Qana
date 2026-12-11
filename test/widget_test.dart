import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fiction/main.dart';
import 'package:fiction/theme/theme_notifier.dart';

void main() {
  testWidgets('App launches without errors', (WidgetTester tester) async {
    // Create a ThemeNotifier with a default dark mode — no SharedPreferences
    // needed in tests because we construct it directly.
    final notifier = ThemeNotifier(ThemeMode.dark);

    await tester.pumpWidget(
      ThemeNotifierScope(
        notifier: notifier,
        child: FictionLibraryApp(themeNotifier: notifier),
      ),
    );

    // App rendered at least one widget — basic smoke check.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
