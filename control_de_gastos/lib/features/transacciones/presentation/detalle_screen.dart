import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/formato/fecha.dart';
import '../../../core/formato/moneda.dart';
import '../../categorias/presentation/categorias_providers.dart';
import '../domain/transaccion.dart';
import 'transaccion_ui.dart';
import 'transacciones_providers.dart';

/// Detalle de una transacción. Relee del provider para reflejar ediciones.
class DetalleScreen extends ConsumerWidget {
  const DetalleScreen({super.key, required this.transaccion});

  final Transaccion transaccion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Re-deriva del historial para mostrar cambios tras editar.
    final t = ref
        .watch(todasLasTransaccionesProvider)
        .maybeWhen(
          data: (lista) => lista.firstWhere(
            (x) => x.id == transaccion.id,
            orElse: () => transaccion,
          ),
          orElse: () => transaccion,
        );

    final mapa = ref.watch(mapaCategoriasProvider);
    final cat = t.categoria != null ? mapa[t.categoria] : null;
    final color = cat != null ? Color(cat.colorHex) : colorTipo(t);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.padScreen,
          16,
          AppDimens.padScreen,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Encabezado(onVolver: () => context.pop()),
            const SizedBox(height: 18),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      inicial(t),
                      style: TextStyle(
                        color: color,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t.nombreLegible,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textoPrimario,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${signoMonto(t)} ${formatearBs(t.montoBs)}',
                    style: AppTheme.numero(
                      size: 38,
                      weight: FontWeight.w700,
                      color: colorMonto(t),
                      letterSpacing: -1.5,
                    ),
                  ),
                  if (t.montoUsd != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${formatearUsd(t.montoUsd!)} · tasa BCV',
                      style: AppTheme.numero(
                        size: 13,
                        weight: FontWeight.w500,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ],
                  if (t.montoEur != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${formatearEur(t.montoEur!)} · tasa BCV',
                      style: AppTheme.numero(
                        size: 13,
                        weight: FontWeight.w500,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  _CategoriaBadge(
                    texto: cat?.nombre ?? 'Sin categoría',
                    color: cat != null ? color : AppColors.textoTenue,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (t.esRechazado) ...[
              const _AvisoRechazado(),
              const SizedBox(height: 14),
            ],
            _TarjetaDatos(
              filas: [
                _Fila('Tipo', etiquetaTipo(t)),
                _Fila('Fecha', formatearFechaLarga(t.fecha)),
                _Fila('Método', metodoLegible(t)),
                if (t.referencia != null) _Fila('Referencia', t.referencia!),
                if (t.bancoDestino != null)
                  _Fila('Banco destino', t.bancoDestino!),
                if (t.comisionBs != null && t.comisionBs! > 0)
                  _Fila('Comisión', formatearBs(t.comisionBs!)),
              ],
            ),
            if (t.nota != null && t.nota!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              _Nota(nota: t.nota!),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () =>
                    context.push('/movimientos/detalle/editar', extra: t),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text(
                  'Editar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textoAzulado,
                  backgroundColor: AppColors.tarjeta,
                  side: const BorderSide(color: AppColors.bordeTarjeta),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.onVolver});

  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onVolver,
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.tarjeta,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.bordeTarjeta),
            ),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textoSecundario,
              size: 24,
            ),
          ),
        ),
        const Expanded(
          child: Text(
            'Detalle',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 40),
      ],
    );
  }
}

class _CategoriaBadge extends StatelessWidget {
  const _CategoriaBadge({required this.texto, required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioPill),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            texto,
            style: const TextStyle(
              color: AppColors.textoAzulado,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvisoRechazado extends StatelessWidget {
  const _AvisoRechazado();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.advertencia.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.advertencia.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.advertencia,
            size: 18,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'El dinero no salió: la transacción fue rechazada. '
              'Solo se cobró la comisión.',
              style: TextStyle(
                color: AppColors.advertencia,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota({required this.nota});

  final String nota;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nota',
            style: TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            nota,
            style: const TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaDatos extends StatelessWidget {
  const _TarjetaDatos({required this.filas});

  final List<_Fila> filas;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Column(
        children: [
          for (var i = 0; i < filas.length; i++)
            _FilaWidget(fila: filas[i], conLinea: i < filas.length - 1),
        ],
      ),
    );
  }
}

class _Fila {
  const _Fila(this.etiqueta, this.valor);
  final String etiqueta;
  final String valor;
}

class _FilaWidget extends StatelessWidget {
  const _FilaWidget({required this.fila, required this.conLinea});

  final _Fila fila;
  final bool conLinea;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: conLinea
            ? const Border(bottom: BorderSide(color: AppColors.bordeTarjeta))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fila.etiqueta,
            style: const TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              fila.valor,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
