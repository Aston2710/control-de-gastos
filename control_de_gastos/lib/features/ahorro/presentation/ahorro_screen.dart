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
import '../data/ahorro_repository.dart';
import '../domain/bolsillo.dart';
import 'bolsillos_providers.dart';
import 'widgets/bolsillo_form_sheet.dart';
import 'widgets/movimiento_ahorro_sheet.dart';
import 'widgets/tarjeta_ahorro_total.dart';

/// Pantalla del ahorro: cuánto hay guardado y dónde.
///
/// El saldo NO se deriva de las transacciones del banco: es un libro propio de
/// aportes y retiros, porque el banco no sabe si el dinero quedó en efectivo o
/// en Binance, ni se entera cuando se retira.
class AhorroScreen extends ConsumerWidget {
  const AhorroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ahorroProvider);

    return Scaffold(
      backgroundColor: AppColors.fondoPantalla,
      appBar: AppBar(
        backgroundColor: AppColors.fondoPantalla,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Ahorro',
          style: TextStyle(
            color: AppColors.textoPrimario,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textoSecundario),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.acento,
          backgroundColor: AppColors.tarjeta,
          onRefresh: () async => refrescarAhorro(ref),
          child: async.when(
            loading: () => const EstadoCargando(),
            error: (e, _) => EstadoError(
              mensaje: e is ApiException
                  ? e.mensaje
                  : 'No se pudo cargar el ahorro.',
              onReintentar: () => refrescarAhorro(ref),
            ),
            data: (ahorro) => ListView(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.padScreen,
                8,
                AppDimens.padScreen,
                28,
              ),
              children: [
                _TarjetaTotal(ahorro: ahorro),
                const SizedBox(height: 16),
                const _Titulo('Dónde está'),
                const SizedBox(height: 10),
                for (final b in ahorro.bolsillos) ...[
                  _FilaBolsillo(bolsillo: b),
                  const SizedBox(height: 10),
                ],
                _BotonNuevoBolsillo(orden: ahorro.bolsillos.length),
                if (ahorro.movimientos.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  const _Titulo('Movimientos'),
                  const SizedBox(height: 10),
                  _Movimientos(ahorro: ahorro),
                ],
                const SizedBox(height: 22),
                const _Titulo('Aportado desde el banco'),
                const SizedBox(height: 4),
                const Text(
                  'Lo que salió de tu cuenta hacia la categoría de ahorro. Es '
                  'histórico: no suma al saldo de arriba, que lo llevas tú.',
                  style: TextStyle(
                    color: AppColors.textoTenue,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                const TarjetaAhorroTotal(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Total ahorrado. Sin conversión entre monedas: si hay bolsillos en monedas
/// distintas, se muestra un subtotal por cada una.
class _TarjetaTotal extends StatelessWidget {
  const _TarjetaTotal({required this.ahorro});

  final Ahorro ahorro;

  @override
  Widget build(BuildContext context) {
    const verde = AppColors.entrada;
    final totales = ahorro.totalPorMoneda.entries
        .where((e) => e.value != 0)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjeta),
        border: Border.all(color: verde.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOTAL AHORRADO',
            style: TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          if (totales.isEmpty)
            Text(
              formatearUsdt(0),
              style: AppTheme.numero(
                size: 30,
                weight: FontWeight.w700,
                color: verde,
                letterSpacing: -0.8,
              ),
            )
          else
            for (final t in totales)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  formatearConSimbolo(t.value, simboloAhorro(t.key)),
                  style: AppTheme.numero(
                    size: 30,
                    weight: FontWeight.w700,
                    color: verde,
                    letterSpacing: -0.8,
                  ),
                ),
              ),
          if (totales.length > 1) ...[
            const SizedBox(height: 6),
            const Text(
              'Monedas distintas no se suman entre sí',
              style: TextStyle(color: AppColors.textoTenue, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilaBolsillo extends ConsumerWidget {
  const _FilaBolsillo({required this.bolsillo});

  final BolsilloConSaldo bolsillo;

  Future<void> _registrar(BuildContext context, WidgetRef ref) async {
    final nuevo = await registrarMovimientoSheet(
      context,
      bolsillo: bolsillo.nombre,
      moneda: bolsillo.moneda,
      saldoActual: bolsillo.saldo,
    );
    if (nuevo == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(ahorroRepositoryProvider)
          .registrarMovimiento(
            bolsilloId: bolsillo.id,
            monto: nuevo.monto,
            fecha: DateTime.now(),
            nota: nuevo.nota,
          );
      refrescarAhorro(ref);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo guardar.'),
        ),
      );
    }
  }

  Future<void> _editar(BuildContext context, WidgetRef ref) async {
    final datos = await bolsilloFormSheet(context, inicial: bolsillo.bolsillo);
    if (datos == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(ahorroRepositoryProvider)
          .renombrarBolsillo(
            bolsillo.id,
            nombre: datos.nombre,
            moneda: datos.moneda,
          );
      refrescarAhorro(ref);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo guardar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _registrar(context, ref),
      onLongPress: () => _editar(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                  Text(
                    bolsillo.nombre,
                    style: const TextStyle(
                      color: AppColors.textoPrimario,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bolsillo.movimientos.isEmpty
                        ? 'Toca para registrar un aporte'
                        : '${bolsillo.movimientos.length} movimiento'
                              '${bolsillo.movimientos.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      color: AppColors.textoTenue,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              formatearConSimbolo(
                bolsillo.saldo,
                simboloAhorro(bolsillo.moneda),
              ),
              style: AppTheme.numero(size: 16, weight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.textoTenue,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }
}

class _BotonNuevoBolsillo extends ConsumerWidget {
  const _BotonNuevoBolsillo({required this.orden});

  final int orden;

  Future<void> _crear(BuildContext context, WidgetRef ref) async {
    final datos = await bolsilloFormSheet(context);
    if (datos == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(ahorroRepositoryProvider)
          .crearBolsillo(
            nombre: datos.nombre,
            moneda: datos.moneda,
            orden: orden,
          );
      refrescarAhorro(ref);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo crear.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _crear(context, ref),
        icon: const Icon(Icons.add_rounded, size: 17),
        label: const Text('Agregar bolsillo'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textoAzulado,
          side: const BorderSide(color: AppColors.bordeTarjeta),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
          ),
        ),
      ),
    );
  }
}

class _Movimientos extends ConsumerWidget {
  const _Movimientos({required this.ahorro});

  final Ahorro ahorro;

  Future<void> _borrar(
    BuildContext context,
    WidgetRef ref,
    MovimientoAhorro m,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.tarjeta,
        title: const Text(
          'Borrar movimiento',
          style: TextStyle(color: AppColors.textoPrimario, fontSize: 16),
        ),
        content: const Text(
          'El saldo del bolsillo se recalcula sin este movimiento.',
          style: TextStyle(color: AppColors.textoSecundario, fontSize: 13),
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
              'Borrar',
              style: TextStyle(color: AppColors.salida),
            ),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await ref.read(ahorroRepositoryProvider).borrarMovimiento(m.id);
      refrescarAhorro(ref);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo borrar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Column(
        children: [
          for (final m in ahorro.movimientos)
            InkWell(
              onLongPress: () => _borrar(context, ref, m),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    Icon(
                      m.esRetiro
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      size: 14,
                      color: m.esRetiro ? AppColors.salida : AppColors.entrada,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ahorro.nombreDe(m.bolsilloId),
                            style: const TextStyle(
                              color: AppColors.textoPrimario,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            m.nota == null
                                ? formatearFechaRelativa(m.fecha)
                                : '${formatearFechaRelativa(m.fecha)} · ${m.nota}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                      '${m.esRetiro ? '−' : '+'}'
                      '${formatearConSimbolo(m.monto.abs(), simboloAhorro(ahorro.monedaDe(m.bolsilloId)))}',
                      style: AppTheme.numero(
                        size: 13,
                        weight: FontWeight.w700,
                        color: m.esRetiro
                            ? AppColors.salida
                            : AppColors.entrada,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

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
