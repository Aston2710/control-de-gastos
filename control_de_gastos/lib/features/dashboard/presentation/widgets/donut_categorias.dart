import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../dashboard_providers.dart';

/// Donut de gasto por categoría. Cada porción usa el color de su categoría
/// (identidad), con "Sin categoría" en gris neutro. El centro muestra el total.
class DonutCategorias extends StatelessWidget {
  const DonutCategorias({
    super.key,
    required this.categorias,
    required this.total,
    required this.moneda,
  });

  final List<GastoCategoria> categorias;
  final double total;
  final MonedaApp moneda;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 56,
              startDegreeOffset: -90,
              sections: [
                for (final c in categorias)
                  PieChartSectionData(
                    value: c.monto,
                    color: Color(c.colorHex),
                    radius: 18,
                    showTitle: false,
                  ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // "Salió" y no "Gastado": el total incluye el traspaso al ahorro,
              // que no es un gasto. Ver la nota de la tarjeta que lo contiene.
              const Text(
                'Salió',
                style: TextStyle(
                  color: AppColors.textoSecundario,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatearEnMoneda(total, moneda),
                style: AppTheme.numero(size: 18, weight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
