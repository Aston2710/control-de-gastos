import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/categoria_local_datasource.dart';
import '../domain/categoria.dart';

/// Estado del catálogo de categorías (persistido localmente).
class CategoriasNotifier extends AsyncNotifier<List<Categoria>> {
  CategoriaLocalDatasource get _ds =>
      ref.read(categoriaLocalDatasourceProvider);

  @override
  Future<List<Categoria>> build() => _ds.cargar();

  Future<void> crear(
    String nombre,
    int colorHex, {
    bool contarEnEstadisticas = true,
  }) async {
    final actual = state.value ?? <Categoria>[];
    final nueva = Categoria(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nombre: nombre.trim(),
      colorHex: colorHex,
      orden: actual.length,
      contarEnEstadisticas: contarEnEstadisticas,
    );
    await _persistir([...actual, nueva]);
  }

  Future<void> editar(
    String id, {
    String? nombre,
    int? colorHex,
    bool? contarEnEstadisticas,
  }) async {
    final actual = state.value ?? <Categoria>[];
    final nuevas = actual
        .map(
          (c) => c.id == id
              ? c.copyWith(
                  nombre: nombre?.trim() ?? c.nombre,
                  colorHex: colorHex ?? c.colorHex,
                  contarEnEstadisticas:
                      contarEnEstadisticas ?? c.contarEnEstadisticas,
                )
              : c,
        )
        .toList();
    await _persistir(nuevas);
  }

  Future<void> eliminar(String id) async {
    final actual = state.value ?? <Categoria>[];
    final nuevas = actual.where((c) => c.id != id).toList();
    await _persistir(_reindexar(nuevas));
  }

  Future<void> reordenar(int viejoIndice, int nuevoIndice) async {
    final actual = [...(state.value ?? <Categoria>[])];
    var destino = nuevoIndice;
    if (destino > viejoIndice) destino -= 1;
    final item = actual.removeAt(viejoIndice);
    actual.insert(destino, item);
    await _persistir(_reindexar(actual));
  }

  bool existeNombre(String nombre, {String? exceptoId}) {
    final actual = state.value ?? <Categoria>[];
    final n = nombre.trim().toLowerCase();
    return actual.any((c) => c.nombre.toLowerCase() == n && c.id != exceptoId);
  }

  List<Categoria> _reindexar(List<Categoria> cats) => [
    for (var i = 0; i < cats.length; i++) cats[i].copyWith(orden: i),
  ];

  Future<void> _persistir(List<Categoria> cats) async {
    await _ds.guardar(cats);
    state = AsyncData(cats);
  }
}

final categoriasProvider =
    AsyncNotifierProvider<CategoriasNotifier, List<Categoria>>(
      CategoriasNotifier.new,
    );

/// Mapa nombre→Categoría para resolver color rápido en listas y detalle.
final mapaCategoriasProvider = Provider<Map<String, Categoria>>((ref) {
  final cats = ref.watch(categoriasProvider).value ?? [];
  return {for (final c in cats) c.nombre: c};
});

/// Nombres de categorías marcadas como "no contar en estadísticas".
/// Sus transacciones se excluyen del donut, gastos, entradas y dinero
/// disponible; solo permanecen como registro en Movimientos.
final categoriasExcluidasProvider = Provider<Set<String>>((ref) {
  final cats = ref.watch(categoriasProvider).value ?? [];
  return {
    for (final c in cats)
      if (!c.contarEnEstadisticas) c.nombre,
  };
});
