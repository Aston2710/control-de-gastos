import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/categoria.dart';

/// Persistencia local del catálogo de categorías (JSON en `shared_preferences`).
class CategoriaLocalDatasource {
  static const _clave = 'categorias_v1';

  Future<List<Categoria>> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_clave);
    if (raw == null || raw.isEmpty) return [];
    final lista = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    final cats = lista.map(Categoria.fromJson).toList();
    cats.sort((a, b) => a.orden.compareTo(b.orden));
    return cats;
  }

  Future<void> guardar(List<Categoria> cats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _clave,
      jsonEncode(cats.map((c) => c.toJson()).toList()),
    );
  }
}

final categoriaLocalDatasourceProvider = Provider(
  (ref) => CategoriaLocalDatasource(),
);
