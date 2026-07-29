import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/estado_cargando.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../../transacciones/data/transaccion_repository.dart';
import '../../transacciones/presentation/transacciones_providers.dart';
import '../domain/categoria.dart';
import 'categorias_providers.dart';
import 'widgets/categoria_form_sheet.dart';

class CategoriasScreen extends ConsumerWidget {
  const CategoriasScreen({super.key});

  Future<void> _confirmarEliminar(
    BuildContext context,
    WidgetRef ref,
    Categoria cat,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.tarjeta,
        title: const Text(
          'Eliminar categoría',
          style: TextStyle(color: AppColors.textoPrimario),
        ),
        content: Text(
          'Los pagos con "${cat.nombre}" volverán a "Sin categoría". '
          '¿Eliminar la categoría?',
          style: const TextStyle(color: AppColors.textoSecundario),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.textoSecundario),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: AppColors.salida),
            ),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    try {
      // Reasignar a "Sin categoría" en todo el historial (decisión del usuario).
      await ref
          .read(transaccionRepositoryProvider)
          .reasignarCategoria(cat.nombre, null);
      await ref.read(categoriasProvider.notifier).eliminar(cat.id);
      refrescarTransacciones(ref);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo eliminar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(categoriasProvider);

    return Scaffold(
      backgroundColor: AppColors.fondoPantalla,
      floatingActionButton: FloatingActionButton(
        onPressed: () => mostrarFormularioCategoria(context),
        backgroundColor: AppColors.acento,
        foregroundColor: AppColors.fondoApp,
        child: const Icon(Icons.add_rounded),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.padScreen,
            8,
            AppDimens.padScreen,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Categorías',
                    style: TextStyle(
                      color: AppColors.textoPrimario,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: async.when(
                  loading: () => const EstadoCargando(),
                  error: (e, _) => EstadoVacio(
                    titulo: 'No se pudo cargar',
                    detalle: '$e',
                    icono: Icons.error_outline_rounded,
                  ),
                  data: (cats) {
                    if (cats.isEmpty) {
                      return EstadoVacio(
                        titulo: 'Sin categorías',
                        detalle:
                            'Crea tu primera categoría con el botón +. '
                            'Luego podrás asignarla a tus pagos.',
                        icono: Icons.sell_outlined,
                        accion: FilledButton.tonal(
                          onPressed: () => mostrarFormularioCategoria(context),
                          child: const Text('Crear categoría'),
                        ),
                      );
                    }
                    return ReorderableListView.builder(
                      padding: const EdgeInsets.only(bottom: 90),
                      itemCount: cats.length,
                      onReorder: (a, b) =>
                          ref.read(categoriasProvider.notifier).reordenar(a, b),
                      itemBuilder: (context, i) {
                        final c = cats[i];
                        return _CategoriaRow(
                          key: ValueKey(c.id),
                          categoria: c,
                          onEditar: () =>
                              mostrarFormularioCategoria(context, existente: c),
                          onEliminar: () => _confirmarEliminar(context, ref, c),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriaRow extends StatelessWidget {
  const _CategoriaRow({
    super.key,
    required this.categoria,
    required this.onEditar,
    required this.onEliminar,
  });

  final Categoria categoria;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onEditar,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.bordeSutil),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Color(categoria.colorHex),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    categoria.nombre,
                    style: const TextStyle(
                      color: AppColors.textoPrimario,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEliminar,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.textoTenue,
                    size: 20,
                  ),
                ),
                const Icon(
                  Icons.drag_handle_rounded,
                  color: AppColors.textoTenue,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
