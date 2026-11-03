import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/transaccion_repository.dart';
import '../domain/revision.dart';
import '../domain/transaccion.dart';

/// Mes seleccionado en formato `yyyy-MM`. Por defecto, el mes actual.
final mesSeleccionadoProvider = StateProvider<String>((ref) {
  final ahora = DateTime.now();
  final mm = ahora.month.toString().padLeft(2, '0');
  return '${ahora.year}-$mm';
});

/// Todas las transacciones (historial completo, todos los meses).
/// Lo usa la pantalla de Movimientos.
final todasLasTransaccionesProvider =
    FutureProvider.autoDispose<List<Transaccion>>((ref) {
      return ref.watch(transaccionRepositoryProvider).obtenerTodas();
    });

/// Transacciones del mes seleccionado (más recientes primero).
/// Lo usan el Dashboard y Estadísticas (Fase 5).
final transaccionesDelMesProvider =
    FutureProvider.autoDispose<List<Transaccion>>((ref) {
      final mes = ref.watch(mesSeleccionadoProvider);
      return ref.watch(transaccionRepositoryProvider).obtenerPorMes(mes);
    });

/// Refresca ambas vistas (historial + mes) tras una edición.
void refrescarTransacciones(WidgetRef ref) {
  ref.invalidate(todasLasTransaccionesProvider);
  ref.invalidate(transaccionesDelMesProvider);
}

enum FiltroMovimientos { todo, gastos, entradas }

/// Conjunto de filtros aplicados en la pantalla de Movimientos.
/// El eje "tipo" tiene acceso rápido con pills; el resto vive en la hoja
/// de filtros. Todos se aplican en memoria sobre el historial completo.
class FiltrosMovimientos {
  const FiltrosMovimientos({
    this.tipo = FiltroMovimientos.todo,
    this.soloTarjeta = false,
    this.categoria,
    this.soloSinCategoria = false,
    this.ocultarNoCuenta = false,
    this.rango,
  });

  final FiltroMovimientos tipo;
  final bool soloTarjeta; // subtipo == 'tarjeta'
  final String? categoria; // null = todas las categorías
  final bool soloSinCategoria; // muestra solo transacciones sin categoría
  final bool ocultarNoCuenta; // esconde categorías "no contar en estadísticas"
  final DateTimeRange? rango; // null = todo el historial

  /// `true` si hay algún filtro más allá del eje "tipo" (para el indicador).
  bool get hayAvanzados =>
      soloTarjeta ||
      categoria != null ||
      soloSinCategoria ||
      ocultarNoCuenta ||
      rango != null;

  FiltrosMovimientos copyWith({
    FiltroMovimientos? tipo,
    bool? soloTarjeta,
    bool? soloSinCategoria,
    bool? ocultarNoCuenta,
    Object? categoria = _sinCambio,
    Object? rango = _sinCambio,
  }) {
    return FiltrosMovimientos(
      tipo: tipo ?? this.tipo,
      soloTarjeta: soloTarjeta ?? this.soloTarjeta,
      soloSinCategoria: soloSinCategoria ?? this.soloSinCategoria,
      ocultarNoCuenta: ocultarNoCuenta ?? this.ocultarNoCuenta,
      categoria: categoria == _sinCambio
          ? this.categoria
          : categoria as String?,
      rango: rango == _sinCambio ? this.rango : rango as DateTimeRange?,
    );
  }
}

/// Centinela para distinguir "no cambiar" de "poner en null" en copyWith.
const Object _sinCambio = Object();

final filtrosMovimientosProvider = StateProvider<FiltrosMovimientos>(
  (ref) => const FiltrosMovimientos(),
);

// ── Bandeja "Por revisar" ─────────────────────────────────────────────────

// Clave local (milisegundos). En Android queda como `flutter.revision_desde`
// en FlutterSharedPreferences; el worker nativo de notificaciones la lee de ahí.
const _kRevisionDesde = 'revision_desde';

/// Fecha de corte de la bandeja: solo entran movimientos que llegaron desde
/// entonces. Se fija la primera vez que se abre la app con esta función, así
/// el historial viejo sin clasificar no aparece. Se siembra en `main`.
Future<DateTime> revisionDesdeGuardada() async {
  final p = await SharedPreferences.getInstance();
  final ms = p.getInt(_kRevisionDesde);
  if (ms != null) return DateTime.fromMillisecondsSinceEpoch(ms);
  final ahora = DateTime.now();
  await p.setInt(_kRevisionDesde, ahora.millisecondsSinceEpoch);
  return ahora;
}

/// Sobrescrito en `main` con [revisionDesdeGuardada]. Sin override (tests),
/// la bandeja considera todo el historial.
final revisionDesdeProvider = Provider<DateTime>(
  (ref) => DateTime.fromMillisecondsSinceEpoch(0),
);

/// Movimientos nuevos sin clasificar, el más reciente primero.
final porRevisarProvider = Provider.autoDispose<AsyncValue<List<Transaccion>>>((
  ref,
) {
  final desde = ref.watch(revisionDesdeProvider);
  return ref
      .watch(todasLasTransaccionesProvider)
      .whenData((todas) => pendientesDeRevision(todas, desde));
});
