import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/api/api_exception.dart';
import '../../../transacciones/data/transaccion_repository.dart';
import '../../../transacciones/presentation/transacciones_providers.dart';
import '../../domain/categoria.dart';
import '../categorias_providers.dart';

/// Muestra el formulario para crear o editar una categoría.
Future<void> mostrarFormularioCategoria(
  BuildContext context, {
  Categoria? existente,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: CategoriaFormSheet(existente: existente),
    ),
  );
}

class CategoriaFormSheet extends ConsumerStatefulWidget {
  const CategoriaFormSheet({super.key, this.existente});

  final Categoria? existente;

  @override
  ConsumerState<CategoriaFormSheet> createState() => _CategoriaFormSheetState();
}

class _CategoriaFormSheetState extends ConsumerState<CategoriaFormSheet> {
  late final TextEditingController _nombre;
  late int _color;
  late bool _contar;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.existente?.nombre ?? '');
    _color = widget.existente?.colorHex ?? paletaCategorias.first;
    _contar = widget.existente?.contarEnEstadisticas ?? true;
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    final notifier = ref.read(categoriasProvider.notifier);
    if (nombre.isEmpty) {
      _aviso('Escribe un nombre para la categoría.');
      return;
    }
    if (notifier.existeNombre(nombre, exceptoId: widget.existente?.id)) {
      _aviso('Ya existe una categoría con ese nombre.');
      return;
    }

    setState(() => _guardando = true);
    try {
      if (widget.existente == null) {
        await notifier.crear(nombre, _color, contarEnEstadisticas: _contar);
      } else {
        final nombreViejo = widget.existente!.nombre;
        await notifier.editar(
          widget.existente!.id,
          nombre: nombre,
          colorHex: _color,
          contarEnEstadisticas: _contar,
        );
        // Renombrar → migrar las transacciones (todo el historial) al nombre nuevo.
        if (nombre != nombreViejo) {
          await ref
              .read(transaccionRepositoryProvider)
              .reasignarCategoria(nombreViejo, nombre);
          refrescarTransacciones(ref);
        }
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _guardando = false);
        _aviso(e is ApiException ? e.mensaje : 'No se pudo guardar.');
      }
    }
  }

  void _aviso(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final esNueva = widget.existente == null;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.fondoPantalla,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
          Text(
            esNueva ? 'Nueva categoría' : 'Editar categoría',
            style: const TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nombre,
            autofocus: esNueva,
            style: const TextStyle(color: AppColors.textoPrimario),
            decoration: InputDecoration(
              hintText: 'Ej. Comida, Transporte…',
              hintStyle: const TextStyle(color: AppColors.textoTenue),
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
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Color',
            style: TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final hex in paletaCategorias)
                GestureDetector(
                  onTap: () => setState(() => _color = hex),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == hex
                            ? AppColors.textoPrimario
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          _ToggleContar(
            valor: _contar,
            onCambio: (v) => setState(() => _contar = v),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _guardando ? null : _guardar,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.acento,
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
                      esNueva ? 'Crear categoría' : 'Guardar cambios',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interruptor "Contar en estadísticas". Si está apagado, las transacciones de
/// la categoría solo quedan como registro y no afectan ningún cálculo.
class _ToggleContar extends StatelessWidget {
  const _ToggleContar({required this.valor, required this.onCambio});

  final bool valor;
  final ValueChanged<bool> onCambio;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Contar en estadísticas',
                  style: TextStyle(
                    color: AppColors.textoPrimario,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Si lo apagas, sus movimientos solo quedan como registro: no '
                  'aparecen en el donut, gastos ni dinero disponible.',
                  style: TextStyle(
                    color: AppColors.textoTenue,
                    fontSize: 12,
                    height: 1.3,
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
