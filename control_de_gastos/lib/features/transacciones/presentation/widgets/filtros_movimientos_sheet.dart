import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../categorias/presentation/categorias_providers.dart';
import '../transacciones_providers.dart';

/// Abre la hoja de filtros de Movimientos. Trabaja sobre un borrador local y
/// solo escribe en `filtrosMovimientosProvider` al pulsar "Aplicar".
Future<void> mostrarFiltrosMovimientos(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const FiltrosMovimientosSheet(),
  );
}

class FiltrosMovimientosSheet extends ConsumerStatefulWidget {
  const FiltrosMovimientosSheet({super.key});

  @override
  ConsumerState<FiltrosMovimientosSheet> createState() =>
      _FiltrosMovimientosSheetState();
}

class _FiltrosMovimientosSheetState
    extends ConsumerState<FiltrosMovimientosSheet> {
  late FiltrosMovimientos _draft;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(filtrosMovimientosProvider);
  }

  void _aplicar() {
    ref.read(filtrosMovimientosProvider.notifier).state = _draft;
    Navigator.of(context).pop();
  }

  void _limpiar() {
    setState(() => _draft = const FiltrosMovimientos());
  }

  Future<void> _elegirRango() async {
    final ahora = DateTime.now();
    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(ahora.year + 1, 12, 31),
      initialDateRange: _draft.rango,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.acento,
            onPrimary: AppColors.fondoApp,
            surface: AppColors.fondoPantalla,
            onSurface: AppColors.textoPrimario,
          ),
        ),
        child: child!,
      ),
    );
    if (rango != null) {
      setState(() => _draft = _draft.copyWith(rango: rango));
    }
  }

  void _esteMes() {
    final ahora = DateTime.now();
    final inicio = DateTime(ahora.year, ahora.month, 1);
    final fin = DateTime(ahora.year, ahora.month + 1, 0);
    setState(
      () => _draft = _draft.copyWith(
        rango: DateTimeRange(start: inicio, end: fin),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriasProvider).value ?? [];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.fondoPantalla,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textoTenue,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Text(
                  'Filtros',
                  style: TextStyle(
                    color: AppColors.textoPrimario,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (_draft.hayAvanzados ||
                    _draft.tipo != FiltroMovimientos.todo)
                  TextButton(
                    onPressed: _limpiar,
                    child: const Text(
                      'Limpiar',
                      style: TextStyle(
                        color: AppColors.acento,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Tipo ──────────────────────────────────────────────────
            const _Etiqueta('Tipo'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final e in const {
                  FiltroMovimientos.todo: 'Todo',
                  FiltroMovimientos.gastos: 'Gastos',
                  FiltroMovimientos.entradas: 'Entradas',
                }.entries)
                  _Pill(
                    texto: e.value,
                    activo: _draft.tipo == e.key,
                    onTap: () =>
                        setState(() => _draft = _draft.copyWith(tipo: e.key)),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Método ────────────────────────────────────────────────
            _SwitchFila(
              titulo: 'Solo tarjeta',
              subtitulo: 'Muestra únicamente pagos con tarjeta.',
              valor: _draft.soloTarjeta,
              onCambio: (v) =>
                  setState(() => _draft = _draft.copyWith(soloTarjeta: v)),
            ),
            const SizedBox(height: 12),
            _SwitchFila(
              titulo: "Ocultar 'no cuenta'",
              subtitulo:
                  'Esconde las categorías que no cuentan en estadísticas.',
              valor: _draft.ocultarNoCuenta,
              onCambio: (v) =>
                  setState(() => _draft = _draft.copyWith(ocultarNoCuenta: v)),
            ),
            const SizedBox(height: 20),

            // ── Categoría ─────────────────────────────────────────────
            const _Etiqueta('Categoría'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(
                  texto: 'Todas',
                  color: AppColors.textoAzulado,
                  activo: _draft.categoria == null && !_draft.soloSinCategoria,
                  onTap: () => setState(
                    () => _draft = _draft.copyWith(
                      categoria: null,
                      soloSinCategoria: false,
                    ),
                  ),
                ),
                _Chip(
                  texto: 'Sin categoría',
                  color: AppColors.textoTenue,
                  activo: _draft.soloSinCategoria,
                  onTap: () => setState(
                    () => _draft = _draft.copyWith(
                      categoria: null,
                      soloSinCategoria: true,
                    ),
                  ),
                ),
                for (final c in cats)
                  _Chip(
                    texto: c.nombre,
                    color: Color(c.colorHex),
                    activo: _draft.categoria == c.nombre,
                    onTap: () => setState(
                      () => _draft = _draft.copyWith(
                        categoria: c.nombre,
                        soloSinCategoria: false,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Rango de fechas ───────────────────────────────────────
            const _Etiqueta('Rango de fechas'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _elegirRango,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tarjeta,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _draft.rango != null
                              ? AppColors.acento
                              : AppColors.bordeTarjeta,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: AppColors.textoSecundario,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _draft.rango == null
                                  ? 'Cualquier fecha'
                                  : _etiquetaRango(_draft.rango!),
                              style: TextStyle(
                                color: _draft.rango == null
                                    ? AppColors.textoTenue
                                    : AppColors.textoPrimario,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (_draft.rango != null)
                            GestureDetector(
                              onTap: () => setState(
                                () => _draft = _draft.copyWith(rango: null),
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: AppColors.textoSecundario,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _Pill(texto: 'Este mes', activo: false, onTap: _esteMes),
              ],
            ),
            const SizedBox(height: 24),

            // ── Aplicar ───────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _aplicar,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.acento,
                  foregroundColor: AppColors.fondoApp,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  'Aplicar filtros',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _etiquetaRango(DateTimeRange r) {
  const meses = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];
  String d(DateTime f) => '${f.day} ${meses[f.month - 1]}';
  return '${d(r.start)} – ${d(r.end)}';
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: const TextStyle(
      color: AppColors.textoSecundario,
      fontSize: 13,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _SwitchFila extends StatelessWidget {
  const _SwitchFila({
    required this.titulo,
    required this.subtitulo,
    required this.valor,
    required this.onCambio,
  });

  final String titulo;
  final String subtitulo;
  final bool valor;
  final ValueChanged<bool> onCambio;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.textoPrimario,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitulo,
                  style: const TextStyle(
                    color: AppColors.textoTenue,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: valor,
            onChanged: onCambio,
            activeTrackColor: AppColors.acento,
            activeThumbColor: AppColors.fondoApp,
            inactiveTrackColor: AppColors.superficieElevada,
            inactiveThumbColor: AppColors.textoTenue,
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.texto, required this.activo, required this.onTap});

  final String texto;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: activo ? AppColors.textoAzulado : AppColors.tarjeta,
          borderRadius: BorderRadius.circular(AppDimens.radioPill),
          border: Border.all(color: AppColors.bordeTarjeta),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: activo ? AppColors.fondoApp : AppColors.textoSecundario,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.texto,
    required this.color,
    required this.activo,
    required this.onTap,
  });

  final String texto;
  final Color color;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: activo ? color.withValues(alpha: 0.18) : AppColors.tarjeta,
          borderRadius: BorderRadius.circular(AppDimens.radioPill),
          border: Border.all(color: activo ? color : AppColors.bordeTarjeta),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              texto,
              style: TextStyle(
                color: activo
                    ? AppColors.textoPrimario
                    : AppColors.textoSecundario,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
