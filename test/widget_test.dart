import 'package:flutter_test/flutter_test.dart';
import 'package:petmed/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('muestra mascotas y navega a recordatorios', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(const PetMedApp());
    await t.pumpAndSettle();
    expect(find.text('Max'), findsWidgets);
    await t.tap(find.text('Recordatorios'));
    await t.pumpAndSettle();
    expect(find.textContaining('Rabia'), findsOneWidget);
  });
}
