import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/json/num_parsers.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/transaccion.dart';

/// Acceso a la tabla `transacciones` de Supabase (rol `anon`: SELECT + UPDATE).
class TransaccionRepository {
  TransaccionRepository(this._client);

  final SupabaseClient _client;

  /// Todas las transacciones (todo el historial), más recientes primero.
  Future<List<Transaccion>> obtenerTodas() async {
    try {
      final data = await _client
          .from('transacciones')
          .select()
          .order('fecha', ascending: false);
      return (data as List)
          .map((e) => Transaccion.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Transacciones de un mes (`mes_corte`, formato `2026-07`), más recientes primero.
  Future<List<Transaccion>> obtenerPorMes(String mes) async {
    try {
      final data = await _client
          .from('transacciones')
          .select()
          .eq('mes_corte', mes)
          .order('fecha', ascending: false);
      return (data as List)
          .map((e) => Transaccion.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Inserta un movimiento manual (registrado por el usuario, no por correo).
  Future<void> insertarManual({
    required String tipo, // 'entrada' | 'salida'
    required double montoBs,
    required DateTime fecha,
    String? concepto,
    String? categoria,
    double? tasaDolar,
    double? montoUsd,
    double? tasaEuro,
    double? montoEur,
  }) async {
    final mes = '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}';
    final emailId = 'manual-${DateTime.now().microsecondsSinceEpoch}';
    try {
      await _client.from('transacciones').insert({
        'email_id': emailId,
        'fecha': fechaParaSupabase(fecha),
        'tipo': tipo,
        'monto_bs': montoBs,
        'tasa_dolar': tasaDolar,
        'monto_usd': montoUsd,
        'tasa_euro': tasaEuro,
        'monto_eur': montoEur,
        'concepto': concepto,
        'categoria': categoria,
        'etiquetas': ['manual'],
        'mes_corte': mes,
      });
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Actualiza SOLO los campos editables por el usuario.
  Future<void> actualizarEditables(
    String id, {
    required String? categoria,
    required String? concepto,
    required String? nota,
    required List<String> etiquetas,
  }) async {
    try {
      await _client
          .from('transacciones')
          .update({
            'categoria': categoria,
            'concepto': concepto,
            'nota': nota,
            'etiquetas': etiquetas,
          })
          .eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Reasigna la categoría de las transacciones con `nombreViejo` a `nombreNuevo`
  /// (o null para "Sin categoría"). Aplica a todo el historial; si se pasa `mes`,
  /// se limita a ese mes. Se usa al renombrar o eliminar categorías.
  Future<void> reasignarCategoria(
    String nombreViejo,
    String? nombreNuevo, {
    String? mes,
  }) async {
    try {
      var filtro = _client
          .from('transacciones')
          .update({'categoria': nombreNuevo})
          .eq('categoria', nombreViejo);
      if (mes != null) filtro = filtro.eq('mes_corte', mes);
      await filtro;
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }
}

final transaccionRepositoryProvider = Provider<TransaccionRepository>(
  (ref) => TransaccionRepository(ref.watch(supabaseClientProvider)),
);
