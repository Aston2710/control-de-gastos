import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/notificaciones/notificaciones_nativas.dart';
import 'core/supabase/supabase_config.dart';
import 'features/dashboard/presentation/dashboard_providers.dart';
import 'features/transacciones/presentation/transacciones_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  // Moneda predeterminada guardada por el usuario (Ajustes).
  final moneda = await monedaGuardada();
  // Corte de la bandeja "Por revisar" (se fija en el primer arranque).
  final revisionDesde = await revisionDesdeGuardada();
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
