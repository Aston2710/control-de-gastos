import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ahorro_repository.dart';
import '../domain/bolsillo.dart';

/// Un bolsillo con su saldo ya calculado y sus movimientos.
@immutable
class BolsilloConSaldo {
  const BolsilloConSaldo({required this.bolsillo, required this.movimientos});

  final Bolsillo bolsillo;

  /// Movimientos del bolsillo, más recientes primero.
  final List<MovimientoAhorro> movimientos;

  String get id => bolsillo.id;
  String get nombre => bolsillo.nombre;
  MonedaAhorro get moneda => bolsillo.monedaAhorro;

  /// Saldo actual: la suma de los movimientos. No se guarda en la BD, se
  /// deriva, así nunca queda desincronizado.
  double get saldo => movimientos.fold(0.0, (s, m) => s + m.monto);

  double get aportado =>
      movimientos.where((m) => !m.esRetiro).fold(0.0, (s, m) => s + m.monto);

  /// Total retirado, en positivo.
  double get retirado =>
      movimientos.where((m) => m.esRetiro).fold(0.0, (s, m) => s - m.monto);
}

/// El ahorro completo: todos los bolsillos con su saldo.
@immutable
class Ahorro {
  const Ahorro({required this.bolsillos});

  final List<BolsilloConSaldo> bolsillos;

  bool get vacio => bolsillos.isEmpty;

  bool get sinMovimientos => bolsillos.every((b) => b.movimientos.isEmpty);

  /// Saldos sumados por moneda. No se convierte entre monedas: el ahorro se
  /// muestra en la unidad de cada bolsillo (sin tasa, decisión del usuario).
  Map<MonedaAhorro, double> get totalPorMoneda {
    final out = <MonedaAhorro, double>{};
    for (final b in bolsillos) {
      out[b.moneda] = (out[b.moneda] ?? 0) + b.saldo;
    }
    return out;
  }

  /// Todos los movimientos de todos los bolsillos, más recientes primero.
  List<MovimientoAhorro> get movimientos {
    final todos = [for (final b in bolsillos) ...b.movimientos]
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
    return todos;
  }

  /// Nombre del bolsillo de un movimiento (para la lista unificada).
  String nombreDe(String bolsilloId) => bolsillos
      .firstWhere(
        (b) => b.id == bolsilloId,
        orElse: () => const BolsilloConSaldo(
          bolsillo: Bolsillo(id: '', nombre: '—'),
          movimientos: [],
        ),
      )
      .nombre;

  MonedaAhorro monedaDe(String bolsilloId) => bolsillos
      .firstWhere(
        (b) => b.id == bolsilloId,
        orElse: () => const BolsilloConSaldo(
          bolsillo: Bolsillo(id: '', nombre: '—'),
          movimientos: [],
        ),
      )
      .moneda;
}

/// Cruza bolsillos con movimientos y calcula los saldos.
Ahorro armarAhorro(
  List<Bolsillo> bolsillos,
  List<MovimientoAhorro> movimientos,
) {
  final porBolsillo = <String, List<MovimientoAhorro>>{};
  for (final m in movimientos) {
    (porBolsillo[m.bolsilloId] ??= []).add(m);
  }
  return Ahorro(
    bolsillos: [
      for (final b in bolsillos)
        BolsilloConSaldo(
          bolsillo: b,
          movimientos: porBolsillo[b.id] ?? const [],
        ),
    ],
  );
}

final bolsillosProvider = FutureProvider.autoDispose<List<Bolsillo>>(
  (ref) => ref.watch(ahorroRepositoryProvider).obtenerBolsillos(),
);

final movimientosAhorroProvider =
    FutureProvider.autoDispose<List<MovimientoAhorro>>(
      (ref) => ref.watch(ahorroRepositoryProvider).obtenerMovimientos(),
    );

/// Estado completo del ahorro: bolsillos + saldos derivados.
final ahorroProvider = Provider.autoDispose<AsyncValue<Ahorro>>((ref) {
  final asyncB = ref.watch(bolsillosProvider);
  final asyncM = ref.watch(movimientosAhorroProvider);
  if (asyncB.isLoading || asyncM.isLoading) return const AsyncLoading();
  final err = asyncB.error ?? asyncM.error;
  if (err != null) return AsyncError(err, StackTrace.current);
  return AsyncData(
    armarAhorro(asyncB.value ?? const [], asyncM.value ?? const []),
  );
});

/// Refresca el ahorro tras crear un bolsillo o registrar un movimiento.
void refrescarAhorro(WidgetRef ref) {
  ref.invalidate(bolsillosProvider);
  ref.invalidate(movimientosAhorroProvider);
}
