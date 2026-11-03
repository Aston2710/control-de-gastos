import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/api/api_exception.dart';
import '../../../../core/formato/fecha.dart';
import '../../../../core/formato/moneda.dart';
import '../../../categorias/presentation/categorias_providers.dart';
import '../../../categorias/presentation/widgets/categoria_selector.dart';
import '../../data/transaccion_repository.dart';
import '../../domain/revision.dart';
import '../../domain/transaccion.dart';
import '../transaccion_ui.dart';
import '../transacciones_providers.dart';

enum ResultadoResolver { cancelado, guardado, guardadoYSiguiente }

/// Hoja rápida para clasificar un movimiento: sugerencias del historial,
/// categoría, concepto y nota. Guarda ella misma y devuelve cómo terminó.
Future<ResultadoResolver> mostrarResolverMovimiento(
  BuildContext context,
  Transaccion transaccion, {
  bool haySiguiente = false,
}) async {
  final r = await showModalBottomSheet<ResultadoResolver>(
    context: context,
    backgroundColor: AppColors.tarjeta,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) =>
        _ResolverSheet(transaccion: transaccion, haySiguiente: haySiguiente),
  );
  return r ?? ResultadoResolver.cancelado;
}

class _ResolverSheet extends ConsumerStatefulWidget {
  const _ResolverSheet({required this.transaccion, required this.haySiguiente});

  final Transaccion transaccion;
  final bool haySiguiente;

  @override
  ConsumerState<_ResolverSheet> createState() => _ResolverSheetState();
}

class _ResolverSheetState extends ConsumerState<_ResolverSheet> {
  late final TextEditingController _concepto;
  late final TextEditingController _nota;
  String? _categoria;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final t = widget.transaccion;
    _concepto = TextEditingController(text: t.concepto ?? '');
    _nota = TextEditingController(text: t.nota ?? '');
  }

  @override
  void dispose() {
    _concepto.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _guardar(ResultadoResolver resultado) async {
    setState(() => _guardando = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final t = widget.transaccion;
    final concepto = _concepto.text.trim();
    final nota = _nota.text.trim();
    try {
      await ref
          .read(transaccionRepositoryProvider)
          .actualizarEditables(
            t.id,
            categoria: _categoria,
            concepto: concepto.isEmpty ? null : concepto,
            nota: nota.isEmpty ? null : nota,
            etiquetas: t.etiquetas,
          );
      refrescarTransacciones(ref);
      navigator.pop(resultado);
    } catch (e) {
      setState(() => _guardando = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo guardar.'),
        ),
      );
    }
  }

  /// "Pago móvil · ****89", "Tarjeta ·· 1234 · Farmatodo"…
  String _destino(Transaccion t) {
    final quien =
        t.comercio ?? t.beneficiario ?? t.contactoDestino ?? t.celularOrigen;
    final metodo = metodoLegible(t);
    return quien == null ? metodo : '$metodo · $quien';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.transaccion;
    final historial = ref.watch(todasLasTransaccionesProvider).value ?? [];
    final catalogo = ref.watch(mapaCategoriasProvider);
    final sugerencias = sugerenciasCategoria(t, historial);
    // Solo se ofrecen categorías que existen en el catálogo actual.
    final chips = sugerencias.items
        .where((s) => catalogo.containsKey(s.categoria))
        .toList();
    final puedeGuardar = !_guardando && _categoria != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textoTenue,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${signoMonto(t)} ${formatearBs(t.montoBs)}',
                style: AppTheme.numero(
                  size: 26,
                  weight: FontWeight.w700,
                  color: colorMonto(t),
                ),
              ),
              if (t.montoUsd != null)
                Text(
                  formatearUsd(t.montoUsd!),
                  style: AppTheme.numero(
                    size: 12,
                    weight: FontWeight.w500,
                    color: AppColors.textoTenue,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                _destino(t),
                style: const TextStyle(
                  color: AppColors.textoPrimario,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatearFechaLarga(t.fecha),
                style: const TextStyle(
                  color: AppColors.textoSecundario,
                  fontSize: 12,
                ),
              ),
              if (chips.isNotEmpty) ...[
                const SizedBox(height: 18),
                _Etiqueta(
                  sugerencias.porTerminacion
                      ? 'Otros pagos con la misma terminación'
                      : 'Otros pagos al mismo destino',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in chips)
                      _ChipSugerencia(
                        sugerencia: s,
                        color: Color(catalogo[s.categoria]!.colorHex),
                        activo: _categoria == s.categoria,
                        onTap: () => setState(() => _categoria = s.categoria),
                      ),
                  ],
                ),
                if (sugerencias.terminacionCompartida) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Ojo: esa terminación la comparten varios números.',
                    style: TextStyle(
                      color: AppColors.advertencia,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 18),
              const _Etiqueta('Categoría'),
              const SizedBox(height: 8),
              CategoriaSelector(
                seleccionada: _categoria,
                onSeleccion: (nombre) => setState(() => _categoria = nombre),
              ),
              const SizedBox(height: 18),
              const _Etiqueta('Concepto'),
              const SizedBox(height: 8),
              _Campo(controller: _concepto, hint: '¿Qué fue? Ej. almuerzo'),
              const SizedBox(height: 12),
              _Campo(controller: _nota, hint: 'Nota opcional'),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: puedeGuardar
                          ? () => _guardar(ResultadoResolver.guardado)
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.acento,
                        minimumSize: const Size.fromHeight(48),
                        side: const BorderSide(color: AppColors.acento),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Guardar',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  if (widget.haySiguiente) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: puedeGuardar
                            ? () =>
                                  _guardar(ResultadoResolver.guardadoYSiguiente)
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.acento,
                          foregroundColor: AppColors.fondoApp,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Guardar y siguiente',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (_categoria == null) ...[
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Elige una categoría para guardar',
                    style: TextStyle(color: AppColors.textoTenue, fontSize: 11),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipSugerencia extends StatelessWidget {
  const _ChipSugerencia({
    required this.sugerencia,
    required this.color,
    required this.activo,
    required this.onTap,
  });

  final Sugerencia sugerencia;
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
          color: color.withValues(alpha: activo ? 0.25 : 0.12),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: color.withValues(alpha: activo ? 1 : 0.5)),
        ),
        child: Text(
          '${sugerencia.categoria} · ${sugerencia.veces} '
          '${sugerencia.veces == 1 ? 'vez' : 'veces'}',
          style: const TextStyle(
            color: AppColors.textoPrimario,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        color: AppColors.textoSecundario,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: AppColors.textoPrimario, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textoTenue, fontSize: 13),
        isDense: true,
        filled: true,
        fillColor: AppColors.fondoPantalla,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.bordeTarjeta),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.bordeTarjeta),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.acento),
        ),
      ),
    );
  }
}
