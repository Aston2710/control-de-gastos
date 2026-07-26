import 'package:flutter/material.dart';

import 'router.dart';
import 'theme/app_theme.dart';

/// Widget raíz de la app.
class BankTrackApp extends StatelessWidget {
  const BankTrackApp({super.key});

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
