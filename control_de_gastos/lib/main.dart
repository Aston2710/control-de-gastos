import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/supabase/supabase_config.dart';
import 'features/dashboard/presentation/dashboard_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  // Moneda predeterminada guardada por el usuario (Ajustes).
  final moneda = await monedaGuardada();

  runApp(
    ProviderScope(
      overrides: [monedaProvider.overrideWith((ref) => moneda)],
      child: const BankTrackApp(),
    ),
  );
}
