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
import '../../categorias/presentation/categorias_providers.dart';
import '../domain/transaccion.dart';
import 'transacciones_providers.dart';
import 'widgets/filtros_movimientos_sheet.dart';
import 'widgets/transaccion_tile.dart';

class MovimientosScreen extends ConsumerWidget {
  const MovimientosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTx = ref.watch(todasLasTransaccionesProvider);
    final filtros = ref.watch(filtrosMovimientosProvider);
    final excluidas = ref.watch(categoriasExcluidasProvider);
    final mapaCategorias = ref.watch(mapaCategoriasProvider);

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
            const Text(
              'Movimientos',
              style: TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              asyncTx.maybeWhen(
                data: (tx) =>
                    '${_aplicarFiltro(tx, filtros, excluidas).length} movimientos · todo el historial',
                orElse: () => ' ',
              ),
              style: const TextStyle(
                color: AppColors.textoTenue,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _BarraFiltros(
              filtros: filtros,
              onTipo: (t) => ref
                  .read(filtrosMovimientosProvider.notifier)
                  .update((f) => f.copyWith(tipo: t)),
              onAbrirFiltros: () => mostrarFiltrosMovimientos(context),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: asyncTx.when(
                loading: () => const EstadoCargando(),
                error: (e, _) => EstadoError(
                  mensaje: e is ApiException
                      ? e.mensaje
                      : 'No se pudieron cargar los movimientos.',
                  onReintentar: () =>
                      ref.invalidate(todasLasTransaccionesProvider),
                ),
                data: (tx) {
                  final lista = _aplicarFiltro(tx, filtros, excluidas);
                  if (lista.isEmpty) {
                    return EstadoVacio(
                      titulo: 'Sin movimientos',
                      detalle: filtros.hayAvanzados ||
                              filtros.tipo != FiltroMovimientos.todo
                          ? 'No hay movimientos para estos filtros.'
                          : 'Aún no hay movimientos.',
                      icono: Icons.receipt_long_rounded,
                    );
                  }
                  final items = _agruparPorMes(lista);
                  return RefreshIndicator(
                    color: AppColors.acento,
                    backgroundColor: AppColors.tarjeta,
                    onRefresh: () async =>
                        ref.invalidate(todasLasTransaccionesProvider),
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final item = items[i];
                        if (item is String) {
                          return _EncabezadoMes(mes: item);
                        }
                        final t = item as Transaccion;
                        final cat = t.categoria != null
                            ? mapaCategorias[t.categoria]
                            : null;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: TransaccionTile(
                            transaccion: t,
                            colorChip: cat != null
                                ? Color(cat.colorHex)
                                : null,
                            onTap: () =>
                                context.push('/movimientos/detalle', extra: t),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Transaccion> _aplicarFiltro(
    List<Transaccion> tx,
    FiltrosMovimientos filtros,
    Set<String> excluidas,
  ) {
    return tx.where((t) {
      // Tipo (Todo / Gastos / Entradas).
      switch (filtros.tipo) {
        case FiltroMovimientos.todo:
          break;
        case FiltroMovimientos.gastos:
          if (t.esEntrada) return false;
        case FiltroMovimientos.entradas:
          if (!t.esEntrada) return false;
      }
      // Solo tarjeta.
      if (filtros.soloTarjeta && t.subtipo != 'tarjeta') return false;
      // Categoría específica.
      if (filtros.categoria != null && t.categoria != filtros.categoria) {
        return false;
      }
      // Solo sin categoría (null, vacío o el literal 'Sin categoría').
      if (filtros.soloSinCategoria && t.tieneCategoria) return false;
      // Ocultar categorías que no cuentan en estadísticas.
      if (filtros.ocultarNoCuenta &&
          t.categoria != null &&
          excluidas.contains(t.categoria)) {
        return false;
      }
      // Rango de fechas (inclusivo por día).
      final rango = filtros.rango;
      if (rango != null) {
        final dia = DateTime(t.fecha.year, t.fecha.month, t.fecha.day);
        final ini = DateTime(
          rango.start.year,
          rango.start.month,
          rango.start.day,
        );
        final fin = DateTime(rango.end.year, rango.end.month, rango.end.day);
        if (dia.isBefore(ini) || dia.isAfter(fin)) return false;
      }
      return true;
    }).toList();
  }

  /// Convierte la lista (ordenada por fecha desc) en items intercalando
  /// encabezados de mes (String) antes de cada grupo.
  List<Object> _agruparPorMes(List<Transaccion> tx) {
    final items = <Object>[];
    String? mesActual;
    for (final t in tx) {
      final mes = t.mesCorte ?? '${t.fecha.year}-${t.fecha.month.toString().padLeft(2, '0')}';
      if (mes != mesActual) {
        mesActual = mes;
        items.add(mes);
      }
      items.add(t);
    }
    return items;
  }
}

class _EncabezadoMes extends StatelessWidget {
  const _EncabezadoMes({required this.mes});

  final String mes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8, left: 4),
      child: Text(
        etiquetaMes(mes),
        style: const TextStyle(
          color: AppColors.textoSecundario,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _BarraFiltros extends StatelessWidget {
  const _BarraFiltros({
    required this.filtros,
    required this.onTipo,
    required this.onAbrirFiltros,
  });

  final FiltrosMovimientos filtros;
  final ValueChanged<FiltroMovimientos> onTipo;
  final VoidCallback onAbrirFiltros;

  static const _opciones = <FiltroMovimientos, String>{
    FiltroMovimientos.todo: 'Todo',
    FiltroMovimientos.gastos: 'Gastos',
    FiltroMovimientos.entradas: 'Entradas',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final entry in _opciones.entries) ...[
          _Pill(
            texto: entry.value,
            activo: entry.key == filtros.tipo,
            onTap: () => onTipo(entry.key),
          ),
          const SizedBox(width: 8),
        ],
        const Spacer(),
        _BotonFiltros(
          activo: filtros.hayAvanzados,
          onTap: onAbrirFiltros,
        ),
      ],
    );
  }
}

/// Botón que abre la hoja de filtros; con punto indicador si hay filtros
/// avanzados activos.
class _BotonFiltros extends StatelessWidget {
  const _BotonFiltros({required this.activo, required this.onTap});

  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: activo
              ? AppColors.acento.withValues(alpha: 0.12)
              : AppColors.tarjeta,
          borderRadius: BorderRadius.circular(AppDimens.radioPill),
          border: Border.all(
            color: activo ? AppColors.acento : AppColors.bordeTarjeta,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 16,
              color: activo ? AppColors.acento : AppColors.textoSecundario,
            ),
            const SizedBox(width: 6),
            Text(
              'Filtros',
              style: TextStyle(
                color: activo ? AppColors.acento : AppColors.textoSecundario,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (activo) ...[
              const SizedBox(width: 6),
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.acento,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.texto, required this.activo, required this.onTap});

  final String texto;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: activo ? AppColors.textoAzulado : AppColors.tarjeta,
          borderRadius: BorderRadius.circular(AppDimens.radioPill),
          border: Border.all(color: AppColors.bordeTarjeta),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: activo ? AppColors.fondoApp : AppColors.textoSecundario,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
