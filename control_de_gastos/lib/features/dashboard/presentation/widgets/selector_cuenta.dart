import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formato/moneda.dart';
import '../../../ahorro/presentation/ahorro_providers.dart';
import '../dashboard_providers.dart';

/// Intercambio de cuentas del inicio: banco (flujo en Bs) ↔ ahorro (reserva en €).
///
/// Cada chip muestra su propio saldo, así que ambas cuentas se leen de un
/// vistazo sin que ninguna ocupe la pantalla completa. Tocar una cambia toda la
/// vista de abajo.
class SelectorCuenta extends ConsumerWidget {
  const SelectorCuenta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activa = ref.watch(cuentaVistaProvider);
    final saldoBs = ref.watch(dineroDisponibleProvider).value;
    final ahorro = ref.watch(ahorroTotalProvider).value;

    return Row(
      children: [
        Expanded(
          child: _Chip(
            etiqueta: 'BANCO',
            monto: saldoBs == null
                ? 'Sin definir'
                : formatearBs(saldoBs, decimales: 0),
            icono: Icons.account_balance_outlined,
            activa: activa == CuentaVista.banco,
            color: AppColors.acento,
            onTap: () => verCuenta(ref, CuentaVista.banco),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Chip(
            etiqueta: 'AHORRO',
            monto: ahorro == null || ahorro.vacio
                ? 'Sin aportes'
                : formatearEur(ahorro.totalEur, decimales: 0),
            icono: Icons.savings_outlined,
            activa: activa == CuentaVista.ahorro,
            color: AppColors.entrada,
            onTap: () => verCuenta(ref, CuentaVista.ahorro),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.etiqueta,
    required this.monto,
    required this.icono,
    required this.activa,
    required this.color,
    required this.onTap,
  });

  final String etiqueta;
  final String monto;
  final IconData icono;
  final bool activa;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: activa,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: activa ? color.withValues(alpha: 0.12) : AppColors.tarjeta,
            borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
            border: Border.all(
              color: activa
                  ? color.withValues(alpha: 0.55)
                  : AppColors.bordeTarjeta,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icono,
                    size: 13,
                    color: activa ? color : AppColors.textoTenue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    etiqueta,
                    style: TextStyle(
                      color: activa ? color : AppColors.textoTenue,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                monto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.numero(
                  size: 16,
                  weight: FontWeight.w700,
                  color: activa
                      ? AppColors.textoPrimario
                      : AppColors.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
