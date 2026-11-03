import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/formato/fecha.dart';
import '../../../core/tasas/tasa_service.dart';
import '../../categorias/presentation/widgets/categoria_selector.dart';
import '../data/transaccion_repository.dart';
import 'transacciones_providers.dart';

class AnadirScreen extends ConsumerStatefulWidget {
  const AnadirScreen({super.key});

  @override
  ConsumerState<AnadirScreen> createState() => _AnadirScreenState();
}

class _AnadirScreenState extends ConsumerState<AnadirScreen> {
  final _monto = TextEditingController();
  final _concepto = TextEditingController();
  bool _esGasto = true;
  String? _categoria;
  DateTime _fecha = DateTime.now();
  bool _guardando = false;

  @override
  void dispose() {
    _monto.dispose();
    _concepto.dispose();
    super.dispose();
  }

  double? get _montoValor =>
      double.tryParse(_monto.text.trim().replaceAll(',', '.'));

  // Elegir el día conserva la hora ya elegida (antes quedaba en 00:00).
  Future<void> _elegirFecha() async {
    final dia = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      helpText: 'Fecha del movimiento',
    );
    if (dia == null || !mounted) return;
    setState(() {
      _fecha = DateTime(
        dia.year,
        dia.month,
        dia.day,
        _fecha.hour,
        _fecha.minute,
      );
    });
  }

  Future<void> _elegirHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fecha),
      helpText: 'Hora del movimiento',
    );
    if (hora == null || !mounted) return;
    setState(() {
      _fecha = DateTime(
        _fecha.year,
        _fecha.month,
        _fecha.day,
        hora.hour,
        hora.minute,
      );
    });
  }

  Future<void> _guardar() async {
    final monto = _montoValor;
    final messenger = ScaffoldMessenger.of(context);
    if (monto == null || monto <= 0) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Ingresa un monto válido en Bs.')),
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      // Tasas BCV para calcular USD y EUR (si la API responde).
      final tasas = await ref.read(tasaServiceProvider).obtener();
      final montoUsd = tasas.usd != null ? monto / tasas.usd! : null;
      final montoEur = tasas.eur != null ? monto / tasas.eur! : null;

      await ref
          .read(transaccionRepositoryProvider)
          .insertarManual(
            tipo: _esGasto ? 'salida' : 'entrada',
            montoBs: monto,
            fecha: _fecha,
            concepto: _concepto.text.trim().isEmpty
                ? null
                : _concepto.text.trim(),
            categoria: _categoria,
            tasaDolar: tasas.usd,
            montoUsd: montoUsd,
            tasaEuro: tasas.eur,
            montoEur: montoEur,
          );

      refrescarTransacciones(ref);
      messenger.showSnackBar(
        const SnackBar(content: Text('Movimiento registrado')),
      );
      setState(() {
        _monto.clear();
        _concepto.clear();
        _categoria = null;
        _fecha = DateTime.now();
        _guardando = false;
      });
    } catch (e) {
      setState(() => _guardando = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo guardar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.padScreen,
          24,
          AppDimens.padScreen,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nuevo movimiento',
              style: TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Registro manual',
              style: TextStyle(color: AppColors.textoTenue, fontSize: 12),
            ),
            const SizedBox(height: 18),
            _ToggleTipo(
              esGasto: _esGasto,
              onCambio: (g) => setState(() => _esGasto = g),
            ),
            const SizedBox(height: 18),
            const _Etiqueta('Monto (Bs)'),
            const SizedBox(height: 8),
            TextField(
              controller: _monto,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              style: const TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              decoration: _decoracion('0,00'),
            ),
            const SizedBox(height: 18),
            const _Etiqueta('Concepto'),
            const SizedBox(height: 8),
            TextField(
              controller: _concepto,
              style: const TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 14,
              ),
              decoration: _decoracion('Ej. Mercado, nómina, taxi…'),
            ),
            const SizedBox(height: 18),
            const _Etiqueta('Categoría'),
            const SizedBox(height: 10),
            CategoriaSelector(
              seleccionada: _categoria,
              onSeleccion: (n) => setState(() => _categoria = n),
            ),
            const SizedBox(height: 18),
            const _Etiqueta('Fecha y hora'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _Pastilla(
                    icono: Icons.calendar_today_rounded,
                    texto: formatearFechaCorta(_fecha),
                    onTap: _elegirFecha,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _Pastilla(
                    icono: Icons.schedule_rounded,
                    texto: formatearHora(_fecha),
                    onTap: _elegirHora,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: _guardando ? null : _guardar,
                style: FilledButton.styleFrom(
                  backgroundColor: _esGasto
                      ? AppColors.salida
                      : AppColors.entrada,
                  foregroundColor: AppColors.fondoApp,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.fondoApp,
                        ),
                      )
                    : Text(
                        _esGasto ? 'Añadir gasto' : 'Añadir entrada',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'El USD y EUR se calculan con la tasa BCV del momento.',
              style: TextStyle(color: AppColors.textoTenue, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoracion(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.textoTenue, fontSize: 14),
    filled: true,
    fillColor: AppColors.tarjeta,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.bordeTarjeta),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.bordeTarjeta),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.acento),
    ),
  );
}

class _ToggleTipo extends StatelessWidget {
  const _ToggleTipo({required this.esGasto, required this.onCambio});

  final bool esGasto;
  final ValueChanged<bool> onCambio;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioPill),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Row(
        children: [
          _opcion('Gasto', esGasto, AppColors.salida, () => onCambio(true)),
          _opcion(
            'Entrada',
            !esGasto,
            AppColors.entrada,
            () => onCambio(false),
          ),
        ],
      ),
    );
  }

  Widget _opcion(String texto, bool activo, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: activo ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimens.radioPill),
          ),
          child: Text(
            texto,
            style: TextStyle(
              color: activo ? AppColors.fondoApp : AppColors.textoSecundario,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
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
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// Pastilla tocable con un icono y un valor: la fecha o la hora.
class _Pastilla extends StatelessWidget {
  const _Pastilla({
    required this.icono,
    required this.texto,
    required this.onTap,
  });

  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.tarjeta,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.bordeTarjeta),
        ),
        child: Row(
          children: [
            Icon(icono, size: 16, color: AppColors.textoSecundario),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textoPrimario,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
