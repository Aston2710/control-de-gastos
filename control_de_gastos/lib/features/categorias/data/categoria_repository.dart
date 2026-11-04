import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../domain/categoria.dart';

/// Catálogo de categorías en la tabla `categorias` de Supabase.
///
/// Antes vivía solo en el teléfono (`shared_preferences`) y se perdió al
/// reinstalar la app (2026-11-02). Regla: ningún dato del usuario se guarda
/// solo en el dispositivo.
class CategoriaRepository {
  CategoriaRepository(this._client);

  final SupabaseClient _client;

  Future<List<Categoria>> obtener() async {
    try {
      final data = await _client.from('categorias').select().order('orden');
      return (data as List)
          .map((e) => _desdeFila(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  Future<void> crear({
    required String nombre,
    required int colorHex,
    required int orden,
    required bool contarEnEstadisticas,
  }) async {
    try {
      await _client.from('categorias').insert({
        'nombre': nombre,
        'color_hex': colorHex,
        'orden': orden,
        'contar_en_estadisticas': contarEnEstadisticas,
      });
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  Future<void> editar(
    String id, {
    String? nombre,
    int? colorHex,
    bool? contarEnEstadisticas,
  }) async {
    final cambios = <String, dynamic>{
      'nombre': ?nombre,
      'color_hex': ?colorHex,
      'contar_en_estadisticas': ?contarEnEstadisticas,
    };
    if (cambios.isEmpty) return;
    try {
      await _client.from('categorias').update(cambios).eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  Future<void> eliminar(String id) async {
    try {
      await _client.from('categorias').delete().eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Guarda el `orden` de cada categoría de la lista.
  Future<void> guardarOrden(List<Categoria> cats) async {
    try {
      for (final c in cats) {
        await _client
            .from('categorias')
            .update({'orden': c.orden})
            .eq('id', c.id);
      }
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  static Categoria _desdeFila(Map<String, dynamic> f) => Categoria(
    id: f['id'] as String,
    nombre: f['nombre'] as String,
    colorHex: (f['color_hex'] as num).toInt(),
    orden: (f['orden'] as num).toInt(),
    contarEnEstadisticas: f['contar_en_estadisticas'] as bool? ?? true,
  );
}

final categoriaRepositoryProvider = Provider<CategoriaRepository>(
  (ref) => CategoriaRepository(ref.watch(supabaseClientProvider)),
);
