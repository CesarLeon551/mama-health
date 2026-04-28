import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_health/app.dart'; // 👈 usa el nombre real de tu proyecto

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MamaHealthApp(),
      ),
    );

    expect(find.byType(MamaHealthApp), findsOneWidget);
  });
}