import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/theme/app_theme.dart';
import '../dashboard_providers.dart';

/// Tarjeta de progreso de la meta de ahorro del mes.
/// Verde = crecimiento. Al alcanzarla, estado celebratorio contenido.
class TarjetaMetaAhorro extends ConsumerWidget {
  const TarjetaMetaAhorro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meta = ref.watch(metaAhorroProvider);
    if (meta == null) return const SizedBox.shrink();

    final tasas = ref.watch(tasasActualesProvider).value;
    final monedaApp = ref.watch(monedaProvider);
    final alcanzada = meta.alcanzada;
    const verde = AppColors.entrada;

    // Equivalencia en la moneda que se está viendo, si difiere de la meta.
    String metaTexto = 'Meta: ${formatearEnMoneda(meta.meta, meta.moneda)}';
    if (tasas != null && monedaApp != meta.moneda) {
      final conv = convertirMoneda(meta.meta, meta.moneda, monedaApp, tasas);
      if (conv != null) {
        metaTexto += ' · ≈ ${formatearEnMoneda(conv, monedaApp)}';
      }
    }

    return GestureDetector(
      // Long-press: abre la pantalla de ahorro (cuánto hay guardado y dónde).
      onLongPress: () => context.push('/inicio/ahorro'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.tarjeta,
          borderRadius: BorderRadius.circular(AppDimens.radioTarjeta),
          border: Border.all(
            color: alcanzada
                ? verde.withValues(alpha: 0.45)
                : AppColors.bordeTarjeta,
          ),
          boxShadow: alcanzada
              ? [
                  BoxShadow(
                    color: verde.withValues(alpha: 0.12),
                    blurRadius: 20,
                    spreadRadius: -4,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Meta de ahorro',
                  style: TextStyle(
                    color: AppColors.textoPrimario,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.fondoPantalla,
                    borderRadius: BorderRadius.circular(AppDimens.radioPill),
                    border: Border.all(color: AppColors.bordeTarjeta),
                  ),
                  child: Text(
                    meta.categoria,
                    style: const TextStyle(
                      color: AppColors.textoSecundario,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  formatearEnMoneda(meta.ahorrado, meta.moneda),
                  style: AppTheme.numero(
                    size: 28,
                    weight: FontWeight.w700,
                    color: verde,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'de ${formatearEnMoneda(meta.meta, meta.moneda)}',
                  style: const TextStyle(
                    color: AppColors.textoSecundario,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Barra(progreso: meta.progreso, color: verde),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (alcanzada)
                  Row(
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: verde,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: AppColors.fondoApp,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '¡Meta alcanzada!',
                        style: TextStyle(
                          color: verde,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    '${(meta.progreso * 100).round()}% ahorrado',
                    style: const TextStyle(
                      color: verde,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (!alcanzada)
                  Text(
                    'Te faltan ${formatearEnMoneda(meta.restante, meta.moneda)}',
                    style: const TextStyle(
                      color: AppColors.textoTenue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              metaTexto,
              style: const TextStyle(color: AppColors.textoTenue, fontSize: 11),
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.bordeTarjeta, height: 1),
            // Entrada visible a la pantalla de ahorro. El long-press de la
            // tarjeta hace lo mismo, pero un gesto oculto no basta como única
            // puerta de acceso.
            InkWell(
              onTap: () => context.push('/inicio/ahorro'),
              child: const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Text(
                      'Ver cuánto tengo ahorrado',
                      style: TextStyle(
                        color: verde,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.chevron_right_rounded, size: 18, color: verde),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({required this.progreso, required this.color});

  final double progreso;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 12,
        color: const Color(0x14FFFFFF),
        child: Align(
          alignment: Alignment.centerLeft,
          child: LayoutBuilder(
            builder: (context, c) => AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              width: c.maxWidth * progreso.clamp(0.0, 1.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.75), color],
                ),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
