import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';

/// Placeholder de pantalla usado durante la Fase 0 (fundaciones).
/// Se reemplaza por la implementación real en fases posteriores.
class PantallaPlaceholder extends StatelessWidget {
  const PantallaPlaceholder({
    super.key,
    required this.titulo,
    required this.icono,
  });

  final String titulo;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.padScreen,
          24,
          AppDimens.padScreen,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const Spacer(),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icono, color: AppColors.textoTenue, size: 44),
                  const SizedBox(height: 12),
                  const Text(
                    'En construcción',
                    style: TextStyle(
                      color: AppColors.textoSecundario,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
