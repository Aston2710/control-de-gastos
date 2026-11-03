import 'package:flutter/material.dart';

import '../core/notificaciones/notificaciones_nativas.dart';
import 'router.dart';
import 'theme/app_theme.dart';

/// Widget raíz de la app.
class BankTrackApp extends StatefulWidget {
  const BankTrackApp({super.key});

  @override
  State<BankTrackApp> createState() => _BankTrackAppState();
}

class _BankTrackAppState extends State<BankTrackApp> {
  @override
  void initState() {
    super.initState();
    // Al tocar una notificación se abre la bandeja (y la hoja del pago).
    NotificacionesNativas.escucharAperturas(_abrir);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificacionesNativas.pedirPermisoSiNuncaSePidio();
      final apertura = await NotificacionesNativas.aperturaPendiente();
      if (apertura != null) _abrir(apertura);
    });
  }

  void _abrir(String apertura) {
    if (apertura == 'revisar') {
      appRouter.go('/inicio/revisar');
    } else {
      appRouter.go(
        Uri(
          path: '/inicio/revisar',
          queryParameters: {'abrir': apertura},
        ).toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BankTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.oscuro,
      routerConfig: appRouter,
    );
  }
}
