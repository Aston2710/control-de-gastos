import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../categorias_providers.dart';
import 'categoria_form_sheet.dart';

/// Selector de categoría: solo permite elegir entre las categorías existentes
/// (más "Sin categoría"). `seleccionada` es el nombre elegido, o null.
class CategoriaSelector extends ConsumerWidget {
  const CategoriaSelector({
    super.key,
    required this.seleccionada,
    required this.onSeleccion,
  });

  /// Nombre de la categoría seleccionada; null = "Sin categoría".
  final String? seleccionada;
  final ValueChanged<String?> onSeleccion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriasProvider).value ?? [];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(
          texto: 'Sin categoría',
          color: AppColors.textoTenue,
          activo: seleccionada == null,
          onTap: () => onSeleccion(null),
        ),
        for (final c in cats)
          _Chip(
            texto: c.nombre,
            color: Color(c.colorHex),
            activo: seleccionada == c.nombre,
            onTap: () => onSeleccion(c.nombre),
          ),
        _ChipAccion(
          texto: 'Nueva',
          onTap: () => mostrarFormularioCategoria(context),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.texto,
    required this.color,
    required this.activo,
    required this.onTap,
  });

  final String texto;
  final Color color;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: activo ? color.withValues(alpha: 0.18) : AppColors.tarjeta,
          borderRadius: BorderRadius.circular(AppDimens.radioPill),
          border: Border.all(color: activo ? color : AppColors.bordeTarjeta),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              texto,
              style: TextStyle(
                color: activo
                    ? AppColors.textoPrimario
                    : AppColors.textoSecundario,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipAccion extends StatelessWidget {
  const _ChipAccion({required this.texto, required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.acento.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimens.radioPill),
          border: Border.all(color: AppColors.acento.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_rounded, size: 16, color: AppColors.acento),
            const SizedBox(width: 4),
            Text(
              texto,
              style: const TextStyle(
                color: AppColors.acento,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
