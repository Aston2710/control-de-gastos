import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/json/num_parsers.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/configuracion.dart';

/// Acceso a la tabla `configuracion` de Supabase (fila única; SELECT + UPDATE).
class ConfiguracionRepository {
  ConfiguracionRepository(this._client);

  final SupabaseClient _client;

  Future<Configuracion?> obtener() async {
    try {
      final data = await _client.from('configuracion').select().limit(1);
      final lista = data as List;
      if (lista.isEmpty) return null;
      return Configuracion.fromJson(lista.first as Map<String, dynamic>);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Actualiza límites, umbral de alerta y moneda predeterminada.
  Future<void> actualizarPreferencias(
    String id, {
    double? limiteMensualBs,
    double? limiteMensualUsd,
    int? alertaPorcentaje,
    String? monedaPrincipal,
  }) async {
    final cambios = <String, dynamic>{};
    if (limiteMensualBs != null) cambios['limite_mensual_bs'] = limiteMensualBs;
    if (limiteMensualUsd != null) {
      cambios['limite_mensual_usd'] = limiteMensualUsd;
    }
    if (alertaPorcentaje != null) {
      cambios['alerta_porcentaje'] = alertaPorcentaje;
    }
    if (monedaPrincipal != null) cambios['moneda_principal'] = monedaPrincipal;
    if (cambios.isEmpty) return;
    try {
      await _client.from('configuracion').update(cambios).eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Configura la meta de ahorro (monto, moneda y categoría que cuenta).
  Future<void> actualizarMetaAhorro(
    String id, {
    required double? monto,
    required String? moneda,
    required String? categoria,
  }) async {
    try {
      await _client
          .from('configuracion')
          .update({
            'meta_ahorro': monto,
            'meta_ahorro_moneda': moneda,
            'meta_ahorro_categoria': categoria,
          })
          .eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Fija el ancla del ahorro total: cuántos euros ya tenías ahorrados.
  ///
  /// [fecha] null (el caso normal) significa "esta base es anterior a todo el
  /// historial": se suma a **todos** los aportes registrados y la trazabilidad
  /// por mes se conserva. Pasar una fecha descarta los aportes anteriores a
  /// ella, y solo tiene sentido para re-anclar el contador desde cero.
  Future<void> actualizarAhorroBase(
    String id,
    double baseEur, {
    DateTime? fecha,
  }) async {
    try {
      await _client
          .from('configuracion')
          .update({
            'ahorro_base_eur': baseEur,
            'ahorro_fecha': fecha == null ? null : fechaParaSupabase(fecha),
          })
          .eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Fija el corte de la bandeja "Por revisar".
  Future<void> actualizarRevisionDesde(String id, DateTime fecha) async {
    try {
      await _client
          .from('configuracion')
          .update({'revision_desde': fechaParaSupabase(fecha)})
          .eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }

  /// Fija el saldo base y la fecha de referencia ("tengo X a partir de ahora").
  Future<void> actualizarSaldo(
    String id,
    double saldoBase,
    DateTime saldoFecha,
  ) async {
    try {
      await _client
          .from('configuracion')
          .update({
            'saldo_base': saldoBase,
            'saldo_fecha': fechaParaSupabase(saldoFecha),
          })
          .eq('id', id);
    } catch (e) {
      throw mapearErrorSupabase(e);
    }
  }
}

final configuracionRepositoryProvider = Provider<ConfiguracionRepository>(
  (ref) => ConfiguracionRepository(ref.watch(supabaseClientProvider)),
);
