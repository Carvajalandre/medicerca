import 'package:flutter_test/flutter_test.dart';
import 'package:medicerca/main.dart';

void main() {
  testWidgets('Muestra el inicio de MediCerca', (tester) async {
    await tester.pumpWidget(const MediCerca());
    expect(find.text('Como podemos\nayudarte hoy?'), findsOneWidget);
    expect(find.text('Agendar una Cita\nMedica'), findsOneWidget);
    expect(find.text('Ver mis Recetas'), findsOneWidget);
  });

  testWidgets('Permite abrir el primer paso de agendamiento', (tester) async {
    await tester.pumpWidget(const MediCerca());
    await tester.tap(find.text('Agendar una Cita\nMedica'));
    await tester.pumpAndSettle();
    expect(find.text('Elija la especialidad'), findsOneWidget);
    expect(find.text('Medicina General'), findsOneWidget);
  });
}
