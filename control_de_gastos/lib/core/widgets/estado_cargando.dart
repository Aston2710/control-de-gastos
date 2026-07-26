import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Indicador de carga estándar de la app.
class EstadoCargando extends StatelessWidget {
  const EstadoCargando({super.key, this.mensaje});

  final String? mensaje;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            color: AppColors.acento,
            strokeWidth: 2.5,
          ),
          if (mensaje != null) ...[
            const SizedBox(height: 16),
            Text(
              mensaje!,
              style: const TextStyle(
                color: AppColors.textoSecundario,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
