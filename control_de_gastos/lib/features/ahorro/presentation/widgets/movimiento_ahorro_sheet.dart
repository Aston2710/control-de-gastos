import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../core/formato/fecha.dart';
import '../../domain/bolsillo.dart';

/// Resultado de registrar un movimiento: monto con signo, cuándo ocurrió y
/// una nota opcional.
class NuevoMovimiento {
  const NuevoMovimiento({required this.monto, required this.fecha, this.nota});

  /// Positivo = aporte, negativo = retiro.
  final double monto;

  /// Cuándo se compró o se retiró. Puede ser anterior a ahora: el movimiento
  /// se registra cuando el usuario se acuerda, no cuando ocurrió.
  final DateTime fecha;

  final String? nota;
}

/// Hoja para registrar un aporte o un retiro de un bolsillo.
///
/// Pide el signo explícitamente (aporte/retiro) en vez de un saldo nuevo: así
/// queda registro de cuánto se movió y por qué, no solo del resultado.
Future<NuevoMovimiento?> registrarMovimientoSheet(
  BuildContext context, {
  required String bolsillo,
  required MonedaAhorro moneda,
  required double saldoActual,
}) {
  return showModalBottomSheet<NuevoMovimiento>(
    context: context,
    backgroundColor: AppColors.tarjeta,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _Formulario(
      bolsillo: bolsillo,
      moneda: moneda,
      saldoActual: saldoActual,
    ),
  );
}

class _Formulario extends StatefulWidget {
  const _Formulario({
    required this.bolsillo,
    required this.moneda,
    required this.saldoActual,
  });

  final String bolsillo;
  final MonedaAhorro moneda;
  final double saldoActual;

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> {
  final _monto = TextEditingController();
  final _nota = TextEditingController();
  bool _esAporte = true;
  String? _error;

  /// Cuándo ocurrió. Arranca en "ahora", que es el caso normal.
  DateTime _fecha = DateTime.now();

  @override
  void dispose() {
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final ahora = DateTime.now();
    final dia = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(ahora.year - 5),
      // Un movimiento ya ocurrió: no tiene sentido fecharlo en el futuro.
      lastDate: ahora,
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

  void _guardar() {
    final valor = double.tryParse(_monto.text.trim().replaceAll(',', '.'));
    if (valor == null || valor <= 0) {
      setState(() => _error = 'Escribe un monto mayor que cero');
      return;
    }
    if (!_esAporte && valor > widget.saldoActual) {
      setState(() {
        _error =
            'No puedes retirar más de lo que hay '
            '(${simboloAhorro(widget.moneda)} ${widget.saldoActual.toStringAsFixed(2)})';
      });
      return;
    }
    Navigator.pop(
      context,
      NuevoMovimiento(
        monto: _esAporte ? valor : -valor,
        fecha: _fecha,
        nota: _nota.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final simbolo = simboloAhorro(widget.moneda);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimens.padScreen,
        18,
        AppDimens.padScreen,
        MediaQuery.of(context).viewInsets.bottom + 22,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.bordeTarjeta,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.bolsillo,
            style: const TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Tienes $simbolo ${widget.saldoActual.toStringAsFixed(2)}',
            style: const TextStyle(color: AppColors.textoTenue, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Opcion(
                  texto: 'Aporte',
                  icono: Icons.arrow_upward_rounded,
                  activa: _esAporte,
                  color: AppColors.entrada,
                  onTap: () => setState(() {
                    _esAporte = true;
                    _error = null;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Opcion(
                  texto: 'Retiro',
                  icono: Icons.arrow_downward_rounded,
                  activa: !_esAporte,
                  color: AppColors.salida,
                  onTap: () => setState(() {
                    _esAporte = false;
                    _error = null;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _monto,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              labelText: 'Monto',
              labelStyle: const TextStyle(color: AppColors.textoSecundario),
              prefixText: '$simbolo ',
              prefixStyle: const TextStyle(
                color: AppColors.textoSecundario,
                fontSize: 16,
              ),
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Cuándo',
            style: TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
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
          const SizedBox(height: 14),
          TextField(
            controller: _nota,
            style: const TextStyle(color: AppColors.textoPrimario),
            decoration: const InputDecoration(
              labelText: 'Nota (opcional)',
              labelStyle: TextStyle(color: AppColors.textoSecundario),
              hintText: 'p. ej. emergencia, compra de divisa…',
              hintStyle: TextStyle(color: AppColors.textoTenue, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _guardar,
              style: FilledButton.styleFrom(
                backgroundColor: _esAporte
                    ? AppColors.entrada
                    : AppColors.salida,
                foregroundColor: AppColors.fondoApp,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radioPill),
                ),
              ),
              child: Text(
                _esAporte ? 'Registrar aporte' : 'Registrar retiro',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pastilla tocable con un icono y un valor: la fecha y la hora del movimiento.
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.fondoPantalla,
          borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
          border: Border.all(color: AppColors.bordeTarjeta),
        ),
        child: Row(
          children: [
            Icon(icono, size: 14, color: AppColors.textoTenue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textoPrimario,
                  fontSize: 13,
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

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.texto,
    required this.icono,
    required this.activa,
    required this.color,
    required this.onTap,
  });

  final String texto;
  final IconData icono;
  final bool activa;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: activa
              ? color.withValues(alpha: 0.14)
              : AppColors.fondoPantalla,
          borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
          border: Border.all(
            color: activa
                ? color.withValues(alpha: 0.6)
                : AppColors.bordeTarjeta,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 15, color: activa ? color : AppColors.textoTenue),
            const SizedBox(width: 7),
            Text(
              texto,
              style: TextStyle(
                color: activa ? color : AppColors.textoSecundario,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
