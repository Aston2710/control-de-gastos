import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/categoria_repository.dart';
import '../domain/categoria.dart';

/// Estado del catálogo de categorías (tabla `categorias` en Supabase).
class CategoriasNotifier extends AsyncNotifier<List<Categoria>> {
  CategoriaRepository get _repo => ref.read(categoriaRepositoryProvider);

  @override
  Future<List<Categoria>> build() => _repo.obtener();

  Future<void> crear(
    String nombre,
    int colorHex, {
    bool contarEnEstadisticas = true,
  }) async {
    await _repo.crear(
      nombre: nombre.trim(),
      colorHex: colorHex,
      orden: (state.value ?? const <Categoria>[]).length,
      contarEnEstadisticas: contarEnEstadisticas,
    );
    await _recargar();
  }

  Future<void> editar(
    String id, {
    String? nombre,
    int? colorHex,
    bool? contarEnEstadisticas,
  }) async {
    await _repo.editar(
      id,
      nombre: nombre?.trim(),
      colorHex: colorHex,
      contarEnEstadisticas: contarEnEstadisticas,
    );
    await _recargar();
  }

  Future<void> eliminar(String id) async {
    await _repo.eliminar(id);
    final restantes = (state.value ?? <Categoria>[])
        .where((c) => c.id != id)
        .toList();
    await _repo.guardarOrden(_reindexar(restantes));
    await _recargar();
  }

  Future<void> reordenar(int viejoIndice, int nuevoIndice) async {
    final actual = [...(state.value ?? <Categoria>[])];
    var destino = nuevoIndice;
    if (destino > viejoIndice) destino -= 1;
    final item = actual.removeAt(viejoIndice);
    actual.insert(destino, item);
    final reordenadas = _reindexar(actual);
    state = AsyncData(reordenadas); // respuesta inmediata en la lista
    await _repo.guardarOrden(reordenadas);
  }

  bool existeNombre(String nombre, {String? exceptoId}) {
    final actual = state.value ?? <Categoria>[];
    final n = nombre.trim().toLowerCase();
    return actual.any((c) => c.nombre.toLowerCase() == n && c.id != exceptoId);
  }

  List<Categoria> _reindexar(List<Categoria> cats) => [
    for (var i = 0; i < cats.length; i++) cats[i].copyWith(orden: i),
  ];

  Future<void> _recargar() async {
    state = AsyncData(await _repo.obtener());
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
