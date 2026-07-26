import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

/// Scaffold principal con la barra de navegación inferior de 4 pestañas.
/// Replica el estilo del prototipo: fondo translúcido, borde superior sutil,
/// pestaña activa en turquesa.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<_NavItem> _items = [
    _NavItem(icono: Icons.home_rounded, label: 'Inicio'),
    _NavItem(icono: Icons.receipt_long_rounded, label: 'Movs'),
    _NavItem(icono: Icons.add_circle_outline_rounded, label: 'Añadir'),
    _NavItem(icono: Icons.bar_chart_rounded, label: 'Stats'),
    _NavItem(icono: Icons.tune_rounded, label: 'Ajustes'),
  ];

  void _irA(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.navFondo,
          border: Border(top: BorderSide(color: AppColors.bordeTarjeta)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < _items.length; i++)
                  _NavButton(
                    item: _items[i],
                    activo: i == navigationShell.currentIndex,
                    onTap: () => _irA(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icono, required this.label});

  final IconData icono;
  final String label;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.activo,
    required this.onTap,
  });

  final _NavItem item;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = activo ? AppColors.acento : AppColors.textoTenue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icono, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
