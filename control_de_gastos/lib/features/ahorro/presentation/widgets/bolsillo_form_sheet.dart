import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../domain/bolsillo.dart';

/// Datos de un bolsillo al crearlo o editarlo.
class DatosBolsillo {
  const DatosBolsillo({required this.nombre, required this.moneda});

  final String nombre;
  final MonedaAhorro moneda;
}

/// Hoja para crear o renombrar un bolsillo (dónde está guardado el ahorro).
Future<DatosBolsillo?> bolsilloFormSheet(
  BuildContext context, {
  Bolsillo? inicial,
}) {
  return showModalBottomSheet<DatosBolsillo>(
    context: context,
    backgroundColor: AppColors.tarjeta,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _Formulario(inicial: inicial),
  );
}

class _Formulario extends StatefulWidget {
  const _Formulario({this.inicial});

  final Bolsillo? inicial;

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> {
  late final TextEditingController _nombre = TextEditingController(
    text: widget.inicial?.nombre ?? '',
  );
  late MonedaAhorro _moneda = widget.inicial?.monedaAhorro ?? MonedaAhorro.usdt;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _guardar() {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      setState(() => _error = 'Ponle un nombre');
      return;
    }
    Navigator.pop(context, DatosBolsillo(nombre: nombre, moneda: _moneda));
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.inicial != null;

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
            editando ? 'Editar bolsillo' : 'Nuevo bolsillo',
            style: const TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Dónde está guardado ese ahorro',
            style: TextStyle(color: AppColors.textoTenue, fontSize: 12),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nombre,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(color: AppColors.textoPrimario),
            decoration: InputDecoration(
              labelText: 'Nombre',
              labelStyle: const TextStyle(color: AppColors.textoSecundario),
              hintText: 'p. ej. Físico, Binance…',
              hintStyle: const TextStyle(
                color: AppColors.textoTenue,
                fontSize: 12,
              ),
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Moneda',
            style: TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final m in MonedaAhorro.values)
                GestureDetector(
                  onTap: () => setState(() => _moneda = m),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: m == _moneda
                          ? AppColors.acento
                          : AppColors.fondoPantalla,
                      borderRadius: BorderRadius.circular(AppDimens.radioPill),
                      border: Border.all(color: AppColors.bordeTarjeta),
                    ),
                    child: Text(
                      simboloAhorro(m),
                      style: TextStyle(
                        color: m == _moneda
                            ? AppColors.fondoApp
                            : AppColors.textoSecundario,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'USDT es el dólar de Binance. Los saldos del ahorro se muestran en '
            'su propia moneda, sin convertir a Bs.',
            style: TextStyle(
              color: AppColors.textoTenue,
              fontSize: 11,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _guardar,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.acento,
                foregroundColor: AppColors.fondoApp,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radioPill),
                ),
              ),
              child: Text(
                editando ? 'Guardar' : 'Crear bolsillo',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
