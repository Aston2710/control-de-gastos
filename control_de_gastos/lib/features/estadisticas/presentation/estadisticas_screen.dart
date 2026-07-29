import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/formato/fecha.dart';
import '../../../core/widgets/estado_cargando.dart';
import '../../../core/widgets/estado_error.dart';
import '../../transacciones/presentation/transacciones_providers.dart';
import '../../dashboard/presentation/dashboard_providers.dart';

class EstadisticasScreen extends ConsumerWidget {
  const EstadisticasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesSeleccionadoProvider);
    final moneda = ref.watch(monedaProvider);
    final async = ref.watch(resumenMesProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.padScreen,
          24,
          AppDimens.padScreen,
          24,
        ),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Estadísticas',
                  style: TextStyle(
                    color: AppColors.textoPrimario,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              _SelectorMonedaMini(moneda: moneda),
            ],
          ),
          const SizedBox(height: 14),
          _SelectorMes(mes: mes),
          const SizedBox(height: 16),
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
                    : 'No se pudieron cargar las estadísticas.',
                onReintentar: () => ref.invalidate(transaccionesDelMesProvider),
              ),
            ),
            data: (resumen) => _Contenido(resumen: resumen, moneda: moneda),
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
    final anterior = ref.watch(gastoMesAnteriorProvider);
    // Denominador del ranking: todas las salidas (incluye el ahorro como fila).
    final total = resumen.salidas;
    // Cifras separadas: gasto real (sin ahorro) y ahorro.
    final gastado = resumen.gastoReal;
    final ahorrado = resumen.ahorro;

    String? tendencia;
    if (anterior != null && anterior > 0) {
      final pct = ((gastado - anterior) / anterior * 100).round();
      tendencia = '${pct >= 0 ? '+' : ''}$pct% vs mes anterior';
    }

    final maxMonto = resumen.categorias.isEmpty
        ? 1.0
        : resumen.categorias.first.monto;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Total gastado (sin ahorro)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.tarjeta,
            borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
            border: Border.all(color: AppColors.bordeTarjeta),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total gastado',
                      style: TextStyle(
                        color: AppColors.textoSecundario,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatearEnMoneda(gastado, moneda),
                      style: AppTheme.numero(
                        size: 26,
                        weight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (tendencia != null)
                Text(
                  tendencia,
                  style: const TextStyle(
                    color: AppColors.textoTenue,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        // Total ahorrado (solo si hay ahorro este mes)
        if (ahorrado > 0) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.tarjeta,
              borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
              border: Border.all(
                color: AppColors.entrada.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.savings_outlined,
                  color: AppColors.entrada,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total ahorrado',
                        style: TextStyle(
                          color: AppColors.textoSecundario,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatearEnMoneda(ahorrado, moneda),
                        style: AppTheme.numero(
                          size: 26,
                          weight: FontWeight.w700,
                          color: AppColors.entrada,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        const Text(
          'Ranking de gasto',
          style: TextStyle(
            color: AppColors.textoPrimario,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        if (resumen.categorias.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 20),
            child: Text(
              'Sin gastos este mes.',
              style: TextStyle(color: AppColors.textoSecundario, fontSize: 13),
            ),
          )
        else
          for (final c in resumen.categorias)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _FilaRanking(
                nombre: c.nombre,
                monto: c.monto,
                colorHex: c.colorHex,
                pct: total <= 0 ? 0 : c.monto / total,
                proporcion: maxMonto <= 0 ? 0 : c.monto / maxMonto,
                moneda: moneda,
              ),
            ),
      ],
    );
  }
}

class _FilaRanking extends StatelessWidget {
  const _FilaRanking({
    required this.nombre,
    required this.monto,
    required this.colorHex,
    required this.pct,
    required this.proporcion,
    required this.moneda,
  });

  final String nombre;
  final double monto;
  final int colorHex;
  final double pct;
  final double proporcion;
  final MonedaApp moneda;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorHex);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bordeSutil),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  nombre,
                  style: const TextStyle(
                    color: AppColors.textoPrimario,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(pct * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.textoTenue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                formatearEnMoneda(monto, moneda),
                style: AppTheme.numero(
                  size: 13,
                  weight: FontWeight.w600,
                  color: AppColors.textoAzulado,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: proporcion.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: const Color(0x0DFFFFFF),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectorMes extends ConsumerWidget {
  const _SelectorMes({required this.mes});

  final String mes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esMesActual = mes == mesActualStr();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioPill),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => ref.read(mesSeleccionadoProvider.notifier).state =
                mesAnterior(mes),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textoSecundario,
              size: 22,
            ),
          ),
          Expanded(
            child: Text(
              etiquetaMes(mes),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: esMesActual
                ? null
                : () => ref.read(mesSeleccionadoProvider.notifier).state =
                      mesSiguiente(mes),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: esMesActual
                  ? AppColors.textoTenue
                  : AppColors.textoSecundario,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectorMonedaMini extends ConsumerWidget {
  const _SelectorMonedaMini({required this.moneda});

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
                  horizontal: 11,
                  vertical: 5,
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
                    fontSize: 12,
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
