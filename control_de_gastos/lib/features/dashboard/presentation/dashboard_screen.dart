import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/formato/fecha.dart';
import '../../../core/formato/moneda.dart';
import '../../../core/tasas/tasa_service.dart';
import '../../../core/widgets/estado_cargando.dart';
import '../../../core/widgets/estado_error.dart';
import '../../ajustes/data/configuracion_repository.dart';
import '../../ajustes/domain/configuracion.dart';
import '../../categorias/presentation/categorias_providers.dart';
import '../../transacciones/domain/transaccion.dart';
import '../../transacciones/presentation/transacciones_providers.dart';
import '../../transacciones/presentation/widgets/transaccion_tile.dart';
import 'dashboard_providers.dart';
import 'widgets/barras_gasto.dart';
import 'widgets/donut_categorias.dart';
import 'widgets/tarjeta_meta_ahorro.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesSeleccionadoProvider);
    final moneda = ref.watch(monedaProvider);
    final asyncResumen = ref.watch(resumenMesProvider);

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.acento,
        backgroundColor: AppColors.tarjeta,
        onRefresh: () async {
          ref.invalidate(transaccionesDelMesProvider);
          // El saldo (dineroDisponibleProvider) se alimenta del historial
          // completo; hay que invalidarlo aquí para que refleje pagos nuevos.
          ref.invalidate(todasLasTransaccionesProvider);
          ref.invalidate(configuracionProvider);
          ref.invalidate(tasasActualesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.padScreen,
            20,
            AppDimens.padScreen,
            24,
          ),
          children: [
            _Cabecera(mes: mes, moneda: moneda),
            const SizedBox(height: 18),
            asyncResumen.when(
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 60),
                child: EstadoCargando(),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.only(top: 40),
                child: EstadoError(
                  mensaje: e is ApiException
                      ? e.mensaje
                      : 'No se pudo cargar el resumen.',
                  onReintentar: () =>
                      ref.invalidate(transaccionesDelMesProvider),
                ),
              ),
              data: (resumen) => _Contenido(resumen: resumen, moneda: moneda),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cabecera extends ConsumerWidget {
  const _Cabecera({required this.mes, required this.moneda});

  final String mes;
  final MonedaApp moneda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esMesActual = mes == mesActualStr();
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              _FlechaMes(
                icono: Icons.chevron_left_rounded,
                onTap: () => ref.read(mesSeleccionadoProvider.notifier).state =
                    mesAnterior(mes),
              ),
              Expanded(
                child: Text(
                  etiquetaMes(mes),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textoPrimario,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _FlechaMes(
                icono: Icons.chevron_right_rounded,
                habilitado: !esMesActual,
                onTap: esMesActual
                    ? null
                    : () => ref.read(mesSeleccionadoProvider.notifier).state =
                          mesSiguiente(mes),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        _SelectorMoneda(moneda: moneda),
      ],
    );
  }
}

class _FlechaMes extends StatelessWidget {
  const _FlechaMes({
    required this.icono,
    required this.onTap,
    this.habilitado = true,
  });

  final IconData icono;
  final VoidCallback? onTap;
  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.tarjeta,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.bordeTarjeta),
        ),
        child: Icon(
          icono,
          size: 20,
          color: habilitado ? AppColors.textoSecundario : AppColors.textoTenue,
        ),
      ),
    );
  }
}

class _SelectorMoneda extends ConsumerWidget {
  const _SelectorMoneda({required this.moneda});

  final MonedaApp moneda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioPill),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Row(
        children: [
          for (final m in MonedaApp.values)
            GestureDetector(
              onTap: () => cambiarMoneda(ref, m),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: m == moneda ? AppColors.acento : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDimens.radioPill),
                ),
                child: Text(
                  simboloMoneda(m),
                  style: TextStyle(
                    color: m == moneda
                        ? AppColors.fondoApp
                        : AppColors.textoSecundario,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.resumen, required this.moneda});

  final ResumenMes resumen;
  final MonedaApp moneda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Las categorías "no contar" no aparecen en el inicio: se excluyen también
    // de la lista de recientes (solo son visibles en el histórico).
    final excluidas = ref.watch(categoriasExcluidasProvider);
    final recientes = ref
        .watch(transaccionesDelMesProvider)
        .maybeWhen(
          data: (tx) => tx
              .where(
                (t) => t.categoria == null || !excluidas.contains(t.categoria),
              )
              .take(3)
              .toList(),
          orElse: () => <Transaccion>[],
        );
    final config = ref.watch(configuracionProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (moneda == MonedaApp.usd) const _NotaMoneda('Montos en dólar BCV'),
        if (moneda == MonedaApp.eur)
          const _NotaMoneda(
            'Montos en euro BCV · algunos movimientos aún no tienen euro',
          ),
        const _AvisoPorRevisar(),
        _TarjetaDinero(moneda: moneda),
        const SizedBox(height: 14),
        _TarjetaBalance(resumen: resumen, moneda: moneda),
        const SizedBox(height: 14),
        config.maybeWhen(
          data: (c) => _TarjetaPresupuesto(
            config: c,
            gastado: resumen.gastoReal,
            moneda: moneda,
          ),
          orElse: () => const SizedBox.shrink(),
        ),
        const SizedBox(height: 14),
        const TarjetaMetaAhorro(),
        const SizedBox(height: 14),
        if (resumen.semanas.isNotEmpty) ...[
          _Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _TituloTarjeta('Gasto por semana'),
                const SizedBox(height: 14),
                BarrasGasto(semanas: resumen.semanas, moneda: moneda),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        _SeccionCategorias(resumen: resumen, moneda: moneda),
        const SizedBox(height: 18),
        _Recientes(recientes: recientes),
      ],
    );
  }
}

/// Aviso de movimientos nuevos sin clasificar. Solo aparece si hay alguno.
class _AvisoPorRevisar extends ConsumerWidget {
  const _AvisoPorRevisar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendientes = ref.watch(porRevisarProvider).value ?? <Transaccion>[];
    if (pendientes.isEmpty) return const SizedBox.shrink();
    final n = pendientes.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.advertencia.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
        child: InkWell(
          onTap: () => context.push('/inicio/revisar'),
          borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
              border: Border.all(
                color: AppColors.advertencia.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.inbox_rounded,
                  color: AppColors.advertencia,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n == 1
                            ? '1 movimiento por revisar'
                            : '$n movimientos por revisar',
                        style: const TextStyle(
                          color: AppColors.textoPrimario,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'El último: ${formatearFechaRelativa(pendientes.first.fecha)}',
                        style: const TextStyle(
                          color: AppColors.textoSecundario,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textoSecundario,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotaMoneda extends StatelessWidget {
  const _NotaMoneda(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(color: AppColors.textoTenue, fontSize: 11),
      ),
    );
  }
}

class _TarjetaBalance extends StatelessWidget {
  const _TarjetaBalance({required this.resumen, required this.moneda});

  final ResumenMes resumen;
  final MonedaApp moneda;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D2D33), Color(0xFF18222B), Color(0xFF1A2026)],
        ),
        border: Border.all(color: AppColors.acento.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Balance del mes',
            style: TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            formatearEnMoneda(resumen.balance, moneda),
            style: AppTheme.numero(
              size: 34,
              weight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniMonto(
                  etiqueta: 'ENTRADAS',
                  valor: resumen.entradas,
                  color: AppColors.entrada,
                  moneda: moneda,
                  arriba: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniMonto(
                  etiqueta: 'SALIDAS',
                  valor: resumen.gastoReal,
                  color: AppColors.salida,
                  moneda: moneda,
                  arriba: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMonto extends StatelessWidget {
  const _MiniMonto({
    required this.etiqueta,
    required this.valor,
    required this.color,
    required this.moneda,
    required this.arriba,
  });

  final String etiqueta;
  final double valor;
  final Color color;
  final MonedaApp moneda;
  final bool arriba;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            arriba ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            color: color,
            size: 15,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  formatearEnMoneda(valor, moneda),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.numero(size: 13, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaDinero extends ConsumerWidget {
  const _TarjetaDinero({required this.moneda});

  final MonedaApp moneda;

  Future<void> _editar(
    BuildContext context,
    WidgetRef ref,
    double? actualBs,
  ) async {
    final cfg = ref.read(configuracionProvider).value;
    if (cfg == null) return;
    final controller = TextEditingController(
      text: actualBs != null ? actualBs.toStringAsFixed(2) : '',
    );
    final messenger = ScaffoldMessenger.of(context);

    final valor = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.tarjeta,
        title: const Text(
          'Dinero disponible',
          style: TextStyle(color: AppColors.textoPrimario, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Cuánto tienes ahora (en Bs)? A partir de este momento, los '
              'movimientos nuevos sumarán o restarán a este saldo.',
              style: TextStyle(color: AppColors.textoSecundario, fontSize: 12),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(color: AppColors.textoPrimario),
              decoration: const InputDecoration(
                prefixText: 'Bs. ',
                prefixStyle: TextStyle(color: AppColors.textoSecundario),
              ),
            ),
          ],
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

    if (valor == null) return;
    try {
      await ref
          .read(configuracionRepositoryProvider)
          .actualizarSaldo(cfg.id, valor, DateTime.now());
      ref.invalidate(configuracionProvider);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo guardar.'),
        ),
      );
    }
  }

  /// Convierte el saldo (en Bs) a la moneda elegida usando la tasa BCV de hoy.
  /// Devuelve null si falta la tasa. En Bs no requiere conversión.
  (String, String?)? _mostrar(double disponibleBs, Tasas? tasas) {
    switch (moneda) {
      case MonedaApp.bs:
        return (formatearBs(disponibleBs), null);
      case MonedaApp.usd:
        final r = tasas?.usd;
        if (r == null || r == 0) return null;
        return (formatearUsd(disponibleBs / r), "a la tasa \$ BCV de hoy");
      case MonedaApp.eur:
        final r = tasas?.eur;
        if (r == null || r == 0) return null;
        return (formatearEur(disponibleBs / r), 'a la tasa € BCV de hoy');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dineroDisponibleProvider);
    final tasas = ref.watch(tasasActualesProvider).value;

    return _Tarjeta(
      child: async.when(
        loading: () => const SizedBox(
          height: 44,
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.acento,
              ),
            ),
          ),
        ),
        error: (_, _) => const Text(
          'No se pudo calcular el saldo',
          style: TextStyle(color: AppColors.textoSecundario, fontSize: 13),
        ),
        data: (valorBs) {
          if (valorBs == null) {
            return Row(
              children: [
                const Expanded(
                  child: Text(
                    'Define cuánto dinero tienes',
                    style: TextStyle(
                      color: AppColors.textoSecundario,
                      fontSize: 13,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _editar(context, ref, null),
                  child: const Text(
                    'Definir',
                    style: TextStyle(
                      color: AppColors.acento,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          }

          final mostrado = _mostrar(valorBs, tasas);
          final texto = mostrado?.$1 ?? formatearBs(valorBs);
          final nota =
              mostrado?.$2 ??
              (moneda != MonedaApp.bs ? 'sin tasa; se muestra en Bs' : null);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dinero disponible',
                      style: TextStyle(
                        color: AppColors.textoSecundario,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      texto,
                      style: AppTheme.numero(
                        size: 26,
                        weight: FontWeight.w700,
                        color: valorBs < 0
                            ? AppColors.salida
                            : AppColors.acento,
                      ),
                    ),
                    if (nota != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        nota,
                        style: const TextStyle(
                          color: AppColors.textoTenue,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _editar(context, ref, valorBs),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.textoTenue,
                  size: 18,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TarjetaPresupuesto extends StatelessWidget {
  const _TarjetaPresupuesto({
    required this.config,
    required this.gastado,
    required this.moneda,
  });

  final Configuracion? config;
  final double gastado;
  final MonedaApp moneda;

  @override
  Widget build(BuildContext context) {
    // Solo hay límite en Bs y USD; en € no hay columna de límite.
    final limite = switch (moneda) {
      MonedaApp.bs => config?.limiteMensualBs,
      MonedaApp.usd => config?.limiteMensualUsd,
      MonedaApp.eur => null,
    };
    if (limite == null || limite <= 0) {
      return _Tarjeta(
        child: Row(
          children: [
            const Icon(
              Icons.savings_outlined,
              color: AppColors.textoTenue,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                moneda == MonedaApp.eur
                    ? 'El presupuesto se controla en Bs o \$'
                    : 'Define un presupuesto mensual en Ajustes',
                style: const TextStyle(
                  color: AppColors.textoSecundario,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final pct = gastado / limite * 100;
    final pctClamp = pct.clamp(0, 100).toDouble();
    final alerta = pct >= (config?.alertaPorcentaje ?? 80);
    final color = alerta ? AppColors.salida : AppColors.acento;

    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Presupuesto del mes',
                style: TextStyle(
                  color: AppColors.textoPrimario,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                formatearEnMoneda(limite, moneda),
                style: AppTheme.numero(
                  size: 12,
                  weight: FontWeight.w600,
                  color: AppColors.textoSecundario,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pctClamp / 100,
              minHeight: 10,
              backgroundColor: const Color(0x14FFFFFF),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${pct.round()}% utilizado',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Gastado: ${formatearEnMoneda(gastado, moneda)}',
                style: const TextStyle(
                  color: AppColors.textoTenue,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (alerta) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.salida.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.salida.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.salida,
                    size: 15,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Alcanzaste el ${config?.alertaPorcentaje ?? 80}% de tu presupuesto',
                      style: const TextStyle(
                        color: AppColors.salida,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SeccionCategorias extends StatelessWidget {
  const _SeccionCategorias({required this.resumen, required this.moneda});

  final ResumenMes resumen;
  final MonedaApp moneda;

  @override
  Widget build(BuildContext context) {
    if (resumen.categorias.isEmpty) {
      return _Tarjeta(
        child: Column(
          children: const [
            Icon(
              Icons.donut_large_rounded,
              color: AppColors.textoTenue,
              size: 36,
            ),
            SizedBox(height: 10),
            Text(
              'Sin gastos este mes',
              style: TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    final total = resumen.salidas;
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _TituloTarjeta('Salidas de la cuenta'),
          const SizedBox(height: 4),
          Text(
            resumen.ahorro > 0
                // El ahorro sí aparece aquí a propósito: responde "¿a dónde se
                // va el dinero que sale del banco?". Pero no es gasto, así que
                // el total no coincide con el del balance ni el presupuesto.
                ? 'Incluye el traspaso al ahorro, que no es un gasto'
                : 'A dónde se fue el dinero que salió del banco',
            style: const TextStyle(color: AppColors.textoTenue, fontSize: 11),
          ),
          const SizedBox(height: 16),
          Center(
            child: DonutCategorias(
              categorias: resumen.categorias,
              total: total,
              moneda: moneda,
            ),
          ),
          const SizedBox(height: 16),
          for (final c in resumen.categorias)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Color(c.colorHex),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      c.nombre,
                      style: const TextStyle(
                        color: AppColors.textoPrimario,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    total <= 0 ? '0%' : '${(c.monto / total * 100).round()}%',
                    style: const TextStyle(
                      color: AppColors.textoTenue,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatearEnMoneda(c.monto, moneda),
                    style: AppTheme.numero(
                      size: 13,
                      weight: FontWeight.w600,
                      color: AppColors.textoAzulado,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Recientes extends StatelessWidget {
  const _Recientes({required this.recientes});

  final List<Transaccion> recientes;

  @override
  Widget build(BuildContext context) {
    if (recientes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recientes',
              style: TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            GestureDetector(
              onTap: () => context.go('/movimientos'),
              child: const Text(
                'Ver todo',
                style: TextStyle(
                  color: AppColors.acento,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final t in recientes)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: TransaccionTile(
              transaccion: t,
              onTap: () => context.push('/movimientos/detalle', extra: t),
            ),
          ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjeta),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: child,
    );
  }
}

class _TituloTarjeta extends StatelessWidget {
  const _TituloTarjeta(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        color: AppColors.textoPrimario,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
