
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velora_bank/screens/dashboard/dashboard_screen.dart';

void main() {
  testWidgets('Velora Bank launches', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DashboardScreen()),
    );

    expect(
      find.text('Your money,'),
      findsOneWidget,
    );
    expect(find.text('your world.'), findsOneWidget);
  });
}
