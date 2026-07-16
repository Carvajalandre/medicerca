import 'package:flutter_test/flutter_test.dart';
import 'package:medicerca/main.dart';

void main() {
  testWidgets('Muestra el registro inicial', (tester) async {
    await tester.pumpWidget(const MediCerca());
    expect(find.text('Bienvenido a CitaMedica'), findsOneWidget);
    expect(find.text('Cedula'), findsOneWidget);
    expect(find.text('Nombres completos'), findsOneWidget);
    expect(find.text('Continuar a gestionar mi cita'), findsOneWidget);
  });

  testWidgets('Valida los datos antes de solicitar ubicacion', (tester) async {
    await tester.pumpWidget(const MediCerca());
    await tester.tap(find.text('Continuar a gestionar mi cita'));
    await tester.pump();
    expect(find.text('Ingresa tu cedula'), findsOneWidget);
    expect(find.text('Ingresa tus nombres completos'), findsOneWidget);
  });
}
