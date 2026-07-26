import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// Diálogo para editar un valor numérico (ej. límite de presupuesto).
/// Devuelve el número ingresado, o null si se cancela.
Future<double?> editarNumeroDialog(
  BuildContext context, {
  required String titulo,
  required String prefijo,
  double? inicial,
}) {
  final controller = TextEditingController(
    text: inicial != null ? inicial.toStringAsFixed(2) : '',
  );
  return showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.tarjeta,
      title: Text(
        titulo,
        style: const TextStyle(color: AppColors.textoPrimario, fontSize: 16),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: AppColors.textoPrimario),
        decoration: InputDecoration(
          prefixText: prefijo,
          prefixStyle: const TextStyle(color: AppColors.textoSecundario),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: AppColors.textoSecundario),
          ),
        ),
        TextButton(
          onPressed: () {
            final v = double.tryParse(
              controller.text.trim().replaceAll(',', '.'),
            );
            Navigator.pop(ctx, v);
          },
          child: const Text(
            'Guardar',
            style: TextStyle(color: AppColors.acento),
          ),
        ),
      ],
    ),
  );
}
