import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formato/fecha.dart';
import '../../../../core/formato/moneda.dart';
import '../../domain/ahorro_total.dart';
import '../ahorro_providers.dart';

/// Tarjeta del ahorro acumulado: la "segunda cuenta".
///
/// A diferencia del resto del Dashboard, **no** depende del mes seleccionado:
/// es patrimonio acumulado sobre todo el historial. Se expresa en € BCV como
/// unidad de referencia; Bs y $ son conversión a la tasa de hoy.
class TarjetaAhorroTotal extends ConsumerWidget {
  const TarjetaAhorroTotal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ahorroTotalProvider);
    final sinCategoria = ref.watch(categoriaAhorroProvider) == null;

    return _Marco(
      child: async.when(
        loading: () => const SizedBox(
          height: 52,
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.entrada,
              ),
            ),
          ),
        ),
        error: (_, _) => const _Mensaje('No se pudo calcular el ahorro'),
        data: (ahorro) {
          if (sinCategoria) {
            return const _Mensaje(
              'Elige en Ajustes qué categoría cuenta como ahorro',
            );
          }
          if (ahorro.vacio) {
            return const _Mensaje('Aún no hay aportes al ahorro registrados');
          }
          return _Contenido(ahorro: ahorro);
        },
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({required this.ahorro});

  final AhorroTotal ahorro;

  @override
  Widget build(BuildContext context) {
    const verde = AppColors.entrada;
    final bs = ahorro.valorHoyBs;
    final usd = ahorro.valorHoyUsd;

    // Equivalencias de hoy. Sin tasa no se muestra nada en vez de inventar.
    final equivalencias = <String>[
      if (bs != null) '≈ ${formatearBs(bs, decimales: 0)}',
      if (usd != null) formatearUsd(usd),
    ].join('  ·  ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              // No es "el ahorro total": ese lo lleva el usuario en los
              // bolsillos. Esto es solo lo que ha salido del banco.
              child: Text(
                'Salió del banco',
                style: TextStyle(
                  color: AppColors.textoSecundario,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.fondoPantalla,
                borderRadius: BorderRadius.circular(AppDimens.radioPill),
                border: Border.all(color: AppColors.bordeTarjeta),
              ),
              child: const Text(
                '€ BCV',
                style: TextStyle(
                  color: AppColors.textoSecundario,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          formatearEur(ahorro.totalEur),
          style: AppTheme.numero(
            size: 30,
            weight: FontWeight.w700,
            color: verde,
            letterSpacing: -0.8,
          ),
        ),
        if (equivalencias.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            equivalencias,
            style: const TextStyle(color: AppColors.textoTenue, fontSize: 12),
          ),
        ],
        if (ahorro.porMes.isNotEmpty) ...[
          const SizedBox(height: 16),
          _BarraPorMes(meses: ahorro.porMes, total: ahorro.aportadoEur),
        ],
        if (ahorro.baseEur > 0) ...[
          const SizedBox(height: 10),
          Text(
            'Incluye ${formatearEur(ahorro.baseEur)} declarados antes del historial',
            style: const TextStyle(color: AppColors.textoTenue, fontSize: 11),
          ),
        ],
        _Valorizacion(ahorro: ahorro),
      ],
    );
  }
}

/// Costo en Bs vs. valor de hoy: cuánto protegió la reserva contra la
/// devaluación. Se oculta por completo si falta la tasa o el costo.
class _Valorizacion extends StatelessWidget {
  const _Valorizacion({required this.ahorro});

  final AhorroTotal ahorro;

  @override
  Widget build(BuildContext context) {
    final ganancia = ahorro.gananciaBs;
    final pct = ahorro.gananciaPct;
    final valorAportado = ahorro.valorAportadoHoyBs;
    if (ganancia == null || pct == null || valorAportado == null) {
      return const SizedBox.shrink();
    }

    final sube = ganancia >= 0;
    final color = sube ? AppColors.entrada : AppColors.salida;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Divider(color: AppColors.bordeTarjeta, height: 1),
        const SizedBox(height: 12),
        _Fila(
          etiqueta: 'Costó',
          valor: formatearBs(ahorro.costoBs, decimales: 0),
        ),
        const SizedBox(height: 6),
        _Fila(
          etiqueta: 'Hoy vale',
          valor: formatearBs(valorAportado, decimales: 0),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(
              sube ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: color,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              '${sube ? '+' : ''}${pct.toStringAsFixed(1)}%',
              style: AppTheme.numero(
                size: 14,
                weight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${sube ? '+' : ''}${formatearBs(ganancia, decimales: 0)} '
                'frente al bolívar',
                style: const TextStyle(
                  color: AppColors.textoTenue,
                  fontSize: 11,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        if (ahorro.gananciaParcial) ...[
          const SizedBox(height: 6),
          const Text(
            'Solo sobre los aportes registrados: lo declarado a mano no tiene '
            'costo en Bs conocido.',
            style: TextStyle(color: AppColors.textoTenue, fontSize: 10.5),
          ),
        ],
      ],
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(
            color: AppColors.textoSecundario,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          valor,
          style: AppTheme.numero(
            size: 13,
            weight: FontWeight.w600,
            color: AppColors.textoPrimario,
          ),
        ),
      ],
    );
  }
}

/// Barra segmentada: cada tramo es un mes, proporcional a lo que aportó.
/// Muestra de qué está hecho el total sin necesitar una meta como techo.
class _BarraPorMes extends StatelessWidget {
  const _BarraPorMes({required this.meses, required this.total});

  final List<AhorroMes> meses;
  final double total;

  @override
  Widget build(BuildContext context) {
    // Solo tramos positivos: un mes con retiro neto no ocupa espacio.
    final tramos = meses.where((m) => m.eur > 0).toList();
    if (tramos.isEmpty || total <= 0) return const SizedBox.shrink();

    const verde = AppColors.entrada;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.radioPill),
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                for (var i = 0; i < tramos.length; i++) ...[
                  if (i > 0) const SizedBox(width: 2),
                  Expanded(
                    flex: (tramos[i].eur / total * 1000).round().clamp(1, 1000),
                    child: ColoredBox(
                      // Los meses más recientes van más sólidos: el degradado
                      // se lee como una línea de tiempo de izquierda a derecha.
                      color: verde.withValues(
                        alpha:
                            0.4 + 0.6 * (i / (tramos.length - 1).clamp(1, 99)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            for (final m in tramos)
              Text(
                '${etiquetaMesCorta(m.mes)} ${formatearEur(m.eur, decimales: 0)}',
                style: const TextStyle(
                  color: AppColors.textoTenue,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Marco extends StatelessWidget {
  const _Marco({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjeta),
        border: Border.all(color: AppColors.entrada.withValues(alpha: 0.22)),
      ),
      child: child,
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.savings_outlined,
          color: AppColors.textoTenue,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
