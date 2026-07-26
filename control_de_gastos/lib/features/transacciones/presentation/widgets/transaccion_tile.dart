import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formato/fecha.dart';
import '../../../../core/formato/moneda.dart';
import '../../domain/transaccion.dart';
import '../transaccion_ui.dart';

/// Fila de una transacción en la lista de movimientos.
class TransaccionTile extends StatelessWidget {
  const TransaccionTile({
    super.key,
    required this.transaccion,
    this.onTap,
    this.colorChip,
  });

  final Transaccion transaccion;
  final VoidCallback? onTap;

  /// Color del chip; si es null se usa el color por tipo.
  final Color? colorChip;

  @override
  Widget build(BuildContext context) {
    final t = transaccion;
    final color = colorChip ?? colorTipo(t);
    final subtitulo = t.tieneCategoria
        ? '${formatearFechaRelativa(t.fecha)} · ${t.categoria}'
        : formatearFechaRelativa(t.fecha);

    return Material(
      color: AppColors.tarjeta,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.bordeSutil),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              // Chip con inicial
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  inicial(t),
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Nombre + subtítulo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.nombreLegible,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textoPrimario,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textoTenue,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Montos (doble moneda: Bs primario, $ BCV secundario)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${signoMonto(t)} ${formatearBs(t.montoBs)}',
                    style: AppTheme.numero(
                      size: 14,
                      weight: FontWeight.w600,
                      color: colorMonto(t),
                    ),
                  ),
                  if (t.montoUsd != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      formatearUsd(t.montoUsd!),
                      style: AppTheme.numero(
                        size: 11,
                        weight: FontWeight.w500,
                        color: AppColors.textoTenue,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
