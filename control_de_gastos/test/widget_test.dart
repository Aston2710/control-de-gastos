import 'package:control_de_gastos/app/app.dart';
import 'package:control_de_gastos/core/tasas/tasa_service.dart';
import 'package:control_de_gastos/features/dashboard/presentation/dashboard_providers.dart';
import 'package:control_de_gastos/features/transacciones/domain/transaccion.dart';
import 'package:control_de_gastos/features/transacciones/presentation/transacciones_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('La app arranca y muestra la navegación de 5 pestañas', (
    tester,
  ) async {
    // Evita descargas de fuentes y provee prefs simuladas en el entorno de pruebas.
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Evita tocar Supabase real: datos vacíos en la prueba.
          todasLasTransaccionesProvider.overrideWith(
            (ref) async => <Transaccion>[],
          ),
          transaccionesDelMesProvider.overrideWith(
            (ref) async => <Transaccion>[],
          ),
          transaccionesMesAnteriorProvider.overrideWith(
            (ref) async => <Transaccion>[],
          ),
          configuracionProvider.overrideWith((ref) async => null),
          tasasActualesProvider.overrideWith((ref) async => const Tasas()),
        ],
        child: const BankTrackApp(),
      ),
    );
    await tester.pump();

    // Etiquetas exclusivas de la barra de navegación.
    expect(find.text('Movs'), findsOneWidget);
    expect(find.text('Añadir'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    // 'Inicio' y 'Ajustes' aparecen en la nav y como título de su pantalla.
    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Ajustes'), findsWidgets);
  });
}
