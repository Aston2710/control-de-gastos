import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../core/api/api_exception.dart';
import '../../categorias/presentation/categorias_providers.dart';
import '../../categorias/presentation/widgets/categoria_selector.dart';
import '../data/transaccion_repository.dart';
import '../domain/transaccion.dart';
import 'transacciones_providers.dart';

/// Edición de los campos permitidos: categoría, concepto, nota y etiquetas.
class EditarTransaccionScreen extends ConsumerStatefulWidget {
  const EditarTransaccionScreen({super.key, required this.transaccion});

  final Transaccion transaccion;

  @override
  ConsumerState<EditarTransaccionScreen> createState() =>
      _EditarTransaccionScreenState();
}

class _EditarTransaccionScreenState
    extends ConsumerState<EditarTransaccionScreen> {
  late final TextEditingController _concepto;
  late final TextEditingController _nota;
  late final TextEditingController _etiquetas;
  String? _categoria;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final t = widget.transaccion;
    _concepto = TextEditingController(text: t.concepto ?? '');
    _nota = TextEditingController(text: t.nota ?? '');
    _etiquetas = TextEditingController(text: t.etiquetas.join(', '));
    // Solo preseleccionar si la categoría guardada existe en el catálogo.
    final mapa = ref.read(mapaCategoriasProvider);
    _categoria = (t.categoria != null && mapa.containsKey(t.categoria))
        ? t.categoria
        : null;
  }

  @override
  void dispose() {
    _concepto.dispose();
    _nota.dispose();
    _etiquetas.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final etiquetas = _etiquetas.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    try {
      await ref
          .read(transaccionRepositoryProvider)
          .actualizarEditables(
            widget.transaccion.id,
            categoria: _categoria,
            concepto: _concepto.text.trim().isEmpty
                ? null
                : _concepto.text.trim(),
            nota: _nota.text.trim().isEmpty ? null : _nota.text.trim(),
            etiquetas: etiquetas,
          );
      refrescarTransacciones(ref);
      messenger.showSnackBar(
        const SnackBar(content: Text('Cambios guardados')),
      );
      router.pop();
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
    return Scaffold(
      backgroundColor: AppColors.fondoPantalla,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.padScreen,
            8,
            AppDimens.padScreen,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Editar movimiento',
                    style: TextStyle(
                      color: AppColors.textoPrimario,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const _Etiqueta('Categoría'),
              const SizedBox(height: 10),
              CategoriaSelector(
                seleccionada: _categoria,
                onSeleccion: (nombre) => setState(() => _categoria = nombre),
              ),
              const SizedBox(height: 20),
              const _Etiqueta('Concepto'),
              const SizedBox(height: 8),
              _Campo(controller: _concepto, hint: 'Ej. Mercado, taxi, nómina…'),
              const SizedBox(height: 20),
              const _Etiqueta('Nota'),
              const SizedBox(height: 8),
              _Campo(controller: _nota, hint: 'Nota opcional', lineas: 3),
              const SizedBox(height: 20),
              const _Etiqueta('Etiquetas'),
              const SizedBox(height: 8),
              _Campo(
                controller: _etiquetas,
                hint: 'Separadas por coma: viaje, reembolsable',
              ),
              const SizedBox(height: 26),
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
                      : const Text(
                          'Guardar cambios',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                ),
              ),
            ],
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

class _Campo extends StatelessWidget {
  const _Campo({required this.controller, required this.hint, this.lineas = 1});

  final TextEditingController controller;
  final String hint;
  final int lineas;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: lineas,
      style: const TextStyle(color: AppColors.textoPrimario, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textoTenue, fontSize: 13),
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
    );
  }
}
