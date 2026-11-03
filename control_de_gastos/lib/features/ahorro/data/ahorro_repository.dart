import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/json/num_parsers.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/bolsillo.dart';

/// Acceso a las tablas `ahorro_bolsillos` y `ahorro_movimientos`.
///
/// A diferencia de `transacciones` (solo-ingesta, la app no inserta), aquí el
/// ahorro lo administra el usuario por completo: crear bolsillos, registrar
/// aportes y retiros.
class AhorroRepository {
  AhorroRepository(this._client);

  final SupabaseClient _client;

  Future<List<Bolsillo>> obtenerBolsillos() async {
    try {
      final data = await _client
          .from('ahorro_bolsillos')
          .select()
          .eq('archivado', false)
          .order('orden');
      return (data as List)
          .map((e) => Bolsillo.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Todos los movimientos, más recientes primero.
  Future<List<MovimientoAhorro>> obtenerMovimientos() async {
    try {
      final data = await _client
          .from('ahorro_movimientos')
          .select()
          .order('fecha', ascending: false);
      return (data as List)
          .map((e) => MovimientoAhorro.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  Future<void> crearBolsillo({
    required String nombre,
    required MonedaAhorro moneda,
    required int orden,
  }) async {
    try {
      await _client.from('ahorro_bolsillos').insert({
        'nombre': nombre,
        'moneda': moneda.name,
        'orden': orden,
      });
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  Future<void> renombrarBolsillo(
    String id, {
    required String nombre,
    required MonedaAhorro moneda,
  }) async {
    try {
      await _client
          .from('ahorro_bolsillos')
          .update({'nombre': nombre, 'moneda': moneda.name})
          .eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Archiva el bolsillo (no lo borra): sus movimientos quedan como historial.
  Future<void> archivarBolsillo(String id) async {
    try {
      await _client
          .from('ahorro_bolsillos')
          .update({'archivado': true})
          .eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Registra un aporte ([monto] positivo) o un retiro ([monto] negativo).
  Future<void> registrarMovimiento({
    required String bolsilloId,
    required double monto,
    required DateTime fecha,
    String? nota,
  }) async {
    try {
      await _client.from('ahorro_movimientos').insert({
        'bolsillo_id': bolsilloId,
        'monto': monto,
        'fecha': fechaParaSupabase(fecha),
        'nota': (nota == null || nota.trim().isEmpty) ? null : nota.trim(),
      });
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  Future<void> borrarMovimiento(String id) async {
    try {
      await _client.from('ahorro_movimientos').delete().eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }
}

final ahorroRepositoryProvider = Provider<AhorroRepository>(
  (ref) => AhorroRepository(ref.watch(supabaseClientProvider)),
);
