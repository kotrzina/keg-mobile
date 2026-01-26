import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pub_dashboard/main.dart';

void main() {
  testWidgets('App renders without errors', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: PubDashboardApp(),
      ),
    );

    // App title is same in both languages
    expect(find.text('Pub Dashboard'), findsOneWidget);
    // Czech is the default language
    expect(find.text('Načítám dashboard...'), findsOneWidget);
  });
}
