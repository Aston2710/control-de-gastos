import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../dashboard_providers.dart';

/// Barras de gasto por semana del mes. Un solo tono (magnitud, no identidad).
class BarrasGasto extends StatelessWidget {
  const BarrasGasto({super.key, required this.semanas, required this.moneda});

  final List<GastoSemana> semanas;
  final MonedaApp moneda;

  @override
  Widget build(BuildContext context) {
    final maxMonto = semanas.fold<double>(
      0,
      (m, s) => s.monto > m ? s.monto : m,
    );
    final maxY = maxMonto <= 0 ? 1.0 : maxMonto * 1.25;

    return SizedBox(
      height: 150,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= semanas.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      semanas[i].label,
                      style: const TextStyle(
                        color: AppColors.textoTenue,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.superficieHover,
              getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                formatearEnMoneda(rod.toY, moneda),
                const TextStyle(
                  color: AppColors.textoPrimario,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < semanas.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: semanas[i].monto,
                    color: AppColors.salida,
                    width: 22,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
