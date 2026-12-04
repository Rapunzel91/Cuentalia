import 'package:flutter_test/flutter_test.dart';
import 'package:cuentalia/main.dart';

void main() {
  testWidgets('Cuentalia arranca y muestra el inicio', (WidgetTester tester) async {
    await tester.pumpWidget(const CuentaliaApp());
    expect(find.text('Cuentalia'), findsWidgets);
    expect(find.text('¿Leemos un cuento?'), findsOneWidget);
  });
}
