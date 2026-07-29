import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/formato/fecha.dart';
import '../../../core/formato/moneda.dart';
import '../../../core/widgets/estado_cargando.dart';
import '../../../core/widgets/estado_error.dart';
import '../../transacciones/presentation/transacciones_providers.dart';
import '../domain/ahorro_total.dart';
import 'ahorro_providers.dart';
import 'widgets/tarjeta_ahorro_total.dart';

/// Vista de la cuenta de ahorro: el detalle completo de la reserva.
///
/// No tiene selector de mes ni de moneda a propósito: es patrimonio acumulado
/// sobre todo el historial y su unidad es el € BCV.
class VistaAhorro extends ConsumerWidget {
  const VistaAhorro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ahorroTotalProvider);
    final sinCategoria = ref.watch(categoriaAhorroProvider) == null;

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 60),
        child: EstadoCargando(),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.only(top: 40),
        child: EstadoError(
          mensaje: e is ApiException
              ? e.mensaje
              : 'No se pudo cargar el ahorro.',
          onReintentar: () => ref.invalidate(todasLasTransaccionesProvider),
        ),
      ),
      data: (ahorro) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TarjetaAhorroTotal(),
          if (!sinCategoria && !ahorro.vacio) ...[
            const SizedBox(height: 14),
            _Resumen(ahorro: ahorro),
            const SizedBox(height: 14),
            _Aportes(ahorro: ahorro),
          ],
          if (sinCategoria) ...[
            const SizedBox(height: 14),
            const _Nota(
              'Ve a Ajustes → Meta de ahorro y elige qué categoría cuenta como '
              'ahorro. Desde ahí también puedes declarar el ahorro previo.',
            ),
          ],
          const SizedBox(height: 8),
          const _Nota(
            'El € BCV es la unidad de referencia, no necesariamente la moneda '
            'guardada: es la tasa que más se acerca a la de compra real.',
          ),
        ],
      ),
    );
  }
}

/// Tres cifras de contexto: promedio por mes, mejor mes y número de aportes.
class _Resumen extends StatelessWidget {
  const _Resumen({required this.ahorro});

  final AhorroTotal ahorro;

  @override
  Widget build(BuildContext context) {
    final meses = ahorro.porMes;
    final mejor = ahorro.mejorMes;
    final aportes = ahorro.aportes.where((a) => !a.esRetiro).length;
    final retiros = ahorro.aportes.where((a) => a.esRetiro).length;

    return Row(
      children: [
        Expanded(
          child: _Cifra(
            etiqueta: 'PROMEDIO / MES',
            valor: formatearEur(ahorro.promedioMensualEur, decimales: 0),
            detalle: '${meses.length} ${meses.length == 1 ? 'mes' : 'meses'}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Cifra(
            etiqueta: 'MEJOR MES',
            valor: mejor == null ? '—' : formatearEur(mejor.eur, decimales: 0),
            detalle: mejor == null ? '' : etiquetaMesCorta(mejor.mes),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Cifra(
            etiqueta: 'APORTES',
            valor: '$aportes',
            detalle: retiros == 0
                ? 'sin retiros'
                : '$retiros ${retiros == 1 ? 'retiro' : 'retiros'}',
          ),
        ),
      ],
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({
    required this.etiqueta,
    required this.valor,
    required this.detalle,
  });

  final String etiqueta;
  final String valor;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: const TextStyle(
              color: AppColors.textoTenue,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.numero(size: 16, weight: FontWeight.w700),
          ),
          if (detalle.isNotEmpty) ...[
            const SizedBox(height: 1),
            Text(
              detalle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textoTenue, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}

/// Historial de aportes agrupado por mes, con la tasa a la que se compró cada uno.
class _Aportes extends StatelessWidget {
  const _Aportes({required this.ahorro});

  final AhorroTotal ahorro;

  @override
  Widget build(BuildContext context) {
    // Del mes más reciente al más antiguo: lo último primero.
    final meses = ahorro.porMes.reversed.toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjeta),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Historial de aportes',
            style: TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Cada aporte con la tasa € BCV del día en que se hizo',
            style: TextStyle(color: AppColors.textoTenue, fontSize: 11),
          ),
          for (final m in meses) ...[
            const SizedBox(height: 16),
            _CabeceraMes(mes: m),
            const SizedBox(height: 8),
            for (final a in _delMes(m.mes)) _FilaAporte(aporte: a),
          ],
        ],
      ),
    );
  }

  /// Aportes de un mes, del más reciente al más antiguo.
  List<AporteAhorro> _delMes(String mes) {
    final lista = ahorro.aportes.where((a) => a.mes == mes).toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }
}

class _CabeceraMes extends StatelessWidget {
  const _CabeceraMes({required this.mes});

  final AhorroMes mes;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            etiquetaMes(mes.mes),
            style: const TextStyle(
              color: AppColors.textoAzulado,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          formatearEur(mes.eur),
          style: AppTheme.numero(
            size: 13,
            weight: FontWeight.w700,
            color: AppColors.entrada,
          ),
        ),
      ],
    );
  }
}

class _FilaAporte extends StatelessWidget {
  const _FilaAporte({required this.aporte});

  final AporteAhorro aporte;

  @override
  Widget build(BuildContext context) {
    final retiro = aporte.esRetiro;
    final color = retiro ? AppColors.salida : AppColors.entrada;

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(
            retiro ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
            color: color,
            size: 14,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${aporte.fecha.day} ${etiquetaMesCorta(aporte.mes)}'
                  '${retiro ? ' · retiro' : ''}',
                  style: const TextStyle(
                    color: AppColors.textoPrimario,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  aporte.tasaEur == null
                      ? formatearBs(aporte.montoBs, decimales: 0)
                      : '${formatearBs(aporte.montoBs, decimales: 0)} '
                            '· a ${formatearBs(aporte.tasaEur!)} / €',
                  style: const TextStyle(
                    color: AppColors.textoTenue,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${retiro ? '−' : '+'}${formatearEur(aporte.montoEur)}',
            style: AppTheme.numero(
              size: 13,
              weight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        color: AppColors.textoTenue,
        fontSize: 11,
        height: 1.35,
      ),
    );
  }
}
