import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/formato/fecha.dart';
import '../../../core/widgets/estado_cargando.dart';
import '../../../core/widgets/estado_error.dart';
import '../../../core/widgets/estado_vacio.dart';
import '../domain/transaccion.dart';
import 'transacciones_providers.dart';
import 'widgets/resolver_movimiento_sheet.dart';
import 'widgets/transaccion_tile.dart';

/// Bandeja de movimientos nuevos sin clasificar.
class PorRevisarScreen extends ConsumerStatefulWidget {
  const PorRevisarScreen({super.key, this.abrirId});

  /// Movimiento cuya hoja se abre al llegar (viene de tocar una notificación).
  final String? abrirId;

  @override
  ConsumerState<PorRevisarScreen> createState() => _PorRevisarScreenState();
}

class _PorRevisarScreenState extends ConsumerState<PorRevisarScreen> {
  // Evita reabrir la hoja cuando la lista se refresca tras guardar.
  bool _abierto = false;

  @override
  void initState() {
    super.initState();
    final id = widget.abrirId;
    if (id == null) return;
    // El pago puede ser más nuevo que lo que la app tenía cargado.
    Future.microtask(() => refrescarTransacciones(ref));
    ref.listenManual(porRevisarProvider, (_, siguiente) {
      if (_abierto || siguiente.isLoading || !siguiente.hasValue) return;
      final t = siguiente.requireValue.where((t) => t.id == id).firstOrNull;
      if (t != null && mounted) {
        _abierto = true;
        revisarDesde(context, ref, t);
      }
    }, fireImmediately: false);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(porRevisarProvider);
    final desde = ref.watch(revisionDesdeProvider);

    return Scaffold(
      backgroundColor: AppColors.fondoPantalla,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.acento,
          backgroundColor: AppColors.tarjeta,
          onRefresh: () async => refrescarTransacciones(ref),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.padScreen,
              8,
              AppDimens.padScreen,
              24,
            ),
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
                    'Por revisar',
                    style: TextStyle(
                      color: AppColors.textoPrimario,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 32, bottom: 16),
                child: Text(
                  'Movimientos sin clasificar desde el '
                  '${formatearFechaCorta(desde)}',
                  style: const TextStyle(
                    color: AppColors.textoTenue,
                    fontSize: 12,
                  ),
                ),
              ),
              async.when(
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: EstadoCargando(),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: EstadoError(
                    mensaje: e is ApiException
                        ? e.mensaje
                        : 'No se pudieron cargar los movimientos.',
                    onReintentar: () => refrescarTransacciones(ref),
                  ),
                ),
                data: (pendientes) {
                  if (pendientes.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: EstadoVacio(
                        titulo: 'Todo al día',
                        detalle: 'No hay movimientos nuevos por clasificar.',
                        icono: Icons.task_alt_rounded,
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final t in pendientes)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: TransaccionTile(
                            transaccion: t,
                            onTap: () => revisarDesde(context, ref, t),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Abre la hoja para [inicio] y, con "Guardar y siguiente", continúa con el
/// siguiente pendiente hasta vaciar la bandeja o cerrar la hoja.
Future<void> revisarDesde(
  BuildContext context,
  WidgetRef ref,
  Transaccion inicio,
) async {
  final hechos = <String>{};
  Transaccion? actual = inicio;
  while (actual != null && context.mounted) {
    final restantes = (ref.read(porRevisarProvider).value ?? <Transaccion>[])
        .where((t) => t.id != actual!.id && !hechos.contains(t.id))
        .toList();
    final r = await mostrarResolverMovimiento(
      context,
      actual,
      haySiguiente: restantes.isNotEmpty,
    );
    if (r != ResultadoResolver.guardadoYSiguiente) return;
    hechos.add(actual.id);
    actual = restantes.isEmpty ? null : restantes.first;
  }
}
