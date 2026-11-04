import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/notificaciones/notificaciones_nativas.dart';
import 'core/supabase/supabase_config.dart';
import 'features/ajustes/data/configuracion_repository.dart';
import 'features/ajustes/domain/configuracion.dart';
import 'features/dashboard/presentation/dashboard_providers.dart';
import 'features/transacciones/presentation/transacciones_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  // Preferencias del usuario: viven en Supabase (`configuracion`), nunca solo
  // en el teléfono. Sin conexión se arranca con valores por defecto.
  final repo = ConfiguracionRepository(Supabase.instance.client);
  Configuracion? cfg;
  DateTime revisionDesde = DateTime.now();
  try {
    cfg = await repo.obtener();
    // Corte de la bandeja "Por revisar" (se fija la primera vez).
    revisionDesde = await revisionDesdeGuardada(cfg, repo);
  } catch (e) {
    debugPrint('Sin configuración al arrancar: $e');
  }
  // Moneda predeterminada guardada por el usuario (Ajustes).
  final moneda = monedaGuardada(cfg);
  // Worker nativo que avisa los pagos nuevos sin clasificar (Android).
  await NotificacionesNativas.activar(desde: revisionDesde);

  runApp(
    ProviderScope(
      overrides: [
        monedaProvider.overrideWith((ref) => moneda),
        revisionDesdeProvider.overrideWithValue(revisionDesde),
      ],
      child: const BankTrackApp(),
    ),
  );
}
