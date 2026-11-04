import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/formato/moneda.dart';
import '../../../core/tasas/tasa_service.dart';
import '../../ajustes/data/configuracion_repository.dart';
import '../../ajustes/domain/configuracion.dart';
import '../../categorias/domain/categoria.dart';
import '../../categorias/presentation/categorias_providers.dart';
import '../../transacciones/data/transaccion_repository.dart';
import '../../transacciones/domain/transaccion.dart';
import '../../transacciones/presentation/transacciones_providers.dart';

/// Color neutro para "Sin categoría".
const int colorSinCategoria = 0xFF5B6770;

enum MonedaApp { bs, usd, eur }

/// Moneda de visualización elegida (Bs, $ BCV o € BCV).
final monedaProvider = StateProvider<MonedaApp>((ref) => MonedaApp.bs);

/// Cambia la moneda activa y la guarda como predeterminada en Supabase
/// (`configuracion.moneda_principal`).
void cambiarMoneda(WidgetRef ref, MonedaApp m) {
  ref.read(monedaProvider.notifier).state = m;
  final repo = ref.read(configuracionRepositoryProvider);
  repo
      .obtener()
      .then((cfg) {
        if (cfg != null) {
          return repo.actualizarPreferencias(cfg.id, monedaPrincipal: m.name);
        }
      })
      .catchError((Object e) => debugPrint('No se guardó la moneda: $e'));
}

/// Moneda predeterminada guardada en [cfg]. Bs si no hay.
MonedaApp monedaGuardada(Configuracion? cfg) =>
    monedaDesde(cfg?.monedaPrincipal);

/// Etiqueta corta de la moneda para el selector.
String simboloMoneda(MonedaApp m) => switch (m) {
  MonedaApp.bs => 'Bs',
  MonedaApp.usd => '\$',
  MonedaApp.eur => '€',
};

/// Convierte el código guardado ('usd'/'eur'/'bs') a [MonedaApp].
MonedaApp monedaDesde(String? codigo) => switch (codigo?.toLowerCase()) {
  'usd' => MonedaApp.usd,
  'eur' => MonedaApp.eur,
  _ => MonedaApp.bs,
};

/// Convierte un valor entre monedas usando las tasas BCV. Null si falta la tasa.
double? convertirMoneda(double valor, MonedaApp desde, MonedaApp a, Tasas t) {
  final bs = switch (desde) {
    MonedaApp.bs => valor,
    MonedaApp.usd => t.usd == null ? null : valor * t.usd!,
    MonedaApp.eur => t.eur == null ? null : valor * t.eur!,
  };
  if (bs == null) return null;
  return switch (a) {
    MonedaApp.bs => bs,
    MonedaApp.usd => (t.usd == null || t.usd == 0) ? null : bs / t.usd!,
    MonedaApp.eur => (t.eur == null || t.eur == 0) ? null : bs / t.eur!,
  };
}

/// Formatea un valor ya expresado en la moneda dada.
String formatearEnMoneda(double valor, MonedaApp m) => switch (m) {
  MonedaApp.bs => formatearBs(valor),
  MonedaApp.usd => formatearUsd(valor),
  MonedaApp.eur => formatearEur(valor),
};

/// Tasas BCV actuales (para convertir el saldo, que se guarda en Bs).
final tasasActualesProvider = FutureProvider.autoDispose<Tasas>(
  (ref) => ref.watch(tasaServiceProvider).obtener(),
);

/// Configuración del usuario (límites, alerta).
final configuracionProvider = FutureProvider.autoDispose<Configuracion?>(
  (ref) => ref.watch(configuracionRepositoryProvider).obtener(),
);

double valorEn(Transaccion t, MonedaApp moneda) => switch (moneda) {
  MonedaApp.bs => t.montoBs,
  MonedaApp.usd => t.montoUsd ?? 0,
  MonedaApp.eur => t.montoEur ?? 0,
};

@immutable
class GastoCategoria {
  const GastoCategoria({
    required this.nombre,
    required this.monto,
    required this.colorHex,
  });
  final String nombre;
  final double monto;
  final int colorHex;
}

@immutable
class GastoSemana {
  const GastoSemana({required this.label, required this.monto});
  final String label;
  final double monto;
}

@immutable
class ResumenMes {
  const ResumenMes({
    required this.entradas,
    required this.salidas,
    required this.ahorro,
    required this.categorias,
    required this.semanas,
  });

  final double entradas;

  /// Todas las salidas del mes, incluido el ahorro (para el donut y el ranking).
  final double salidas;

  /// Parte de [salidas] que es ahorro (categoría de la meta de ahorro).
  final double ahorro;

  final List<GastoCategoria> categorias;
  final List<GastoSemana> semanas;

  /// Gasto real: salidas sin contar el ahorro. Base del balance y del presupuesto.
  double get gastoReal => salidas - ahorro;

  /// Balance del mes: el ahorro no se resta (es dinero guardado, no gastado).
  double get balance => entradas - gastoReal;
}

/// `true` si la transacción cuenta en estadísticas: sin categoría, o con una
/// categoría cuyo flag `contarEnEstadisticas` no esté apagado.
bool cuentaEnEstadisticas(Transaccion t, Map<String, Categoria> catalogo) =>
    t.categoria == null ||
    (catalogo[t.categoria]?.contarEnEstadisticas ?? true);

ResumenMes calcularResumen(
  List<Transaccion> tx,
  MonedaApp moneda,
  Map<String, Categoria> catalogo, {
  String? categoriaAhorro,
}) {
  // Excluye de todos los cálculos las categorías marcadas como "no contar".
  final visibles = tx.where((t) => cuentaEnEstadisticas(t, catalogo)).toList();

  var entradas = 0.0;
  var salidas = 0.0;
  var ahorro = 0.0;
  final porCat = <String, double>{};

  for (final t in visibles) {
    if (t.esEntrada) {
      entradas += valorEn(t, moneda);
    } else if (t.esSalida) {
      final v = valorEn(t, moneda);
      salidas += v;
      // El ahorro cuenta en salidas y en el donut, pero se separa del gasto real.
      if (categoriaAhorro != null && t.categoria == categoriaAhorro) {
        ahorro += v;
      }
      final nombre = (t.categoria != null && catalogo.containsKey(t.categoria))
          ? t.categoria!
          : 'Sin categoría';
      porCat[nombre] = (porCat[nombre] ?? 0) + v;
    }
  }

  final categorias =
      porCat.entries
          .map(
            (e) => GastoCategoria(
              nombre: e.key,
              monto: e.value,
              colorHex: catalogo[e.key]?.colorHex ?? colorSinCategoria,
            ),
          )
          .toList()
        ..sort((a, b) => b.monto.compareTo(a.monto));

  return ResumenMes(
    entradas: entradas,
    salidas: salidas,
    ahorro: ahorro,
    categorias: categorias,
    semanas: _gastoPorSemana(visibles, moneda, categoriaAhorro),
  );
}

List<GastoSemana> _gastoPorSemana(
  List<Transaccion> tx,
  MonedaApp moneda,
  String? categoriaAhorro,
) {
  final buckets = <int, double>{};
  var maxSemana = 0;
  for (final t in tx) {
    if (!t.esSalida) continue;
    // El ahorro no es gasto: no entra en las barras semanales.
    if (categoriaAhorro != null && t.categoria == categoriaAhorro) continue;
    final semana = ((t.fecha.day - 1) ~/ 7); // 0..4
    if (semana > maxSemana) maxSemana = semana;
    buckets[semana] = (buckets[semana] ?? 0) + valorEn(t, moneda);
  }
  return [
    for (var i = 0; i <= maxSemana; i++)
      GastoSemana(label: 'S${i + 1}', monto: buckets[i] ?? 0),
  ];
}

/// Calcula el dinero disponible en Bs: parte de [base] y aplica cada movimiento
/// con fecha posterior a [desde].
///
/// - `entrada` suma su monto, `salida` lo resta.
/// - La **comisión** siempre se resta (es dinero que salió de la cuenta), en
///   cualquier tipo de movimiento, incluidos los `rechazado` (donde el monto no
///   sale pero la comisión de Bs. 2 sí se cobró).
/// - Las categorías "no contar" ([excluidas]) no afectan el saldo (ni su monto
///   ni su comisión).
double calcularDisponible(
  double base,
  DateTime? desde,
  List<Transaccion> txs,
  Set<String> excluidas,
) {
  var total = base;
  for (final t in txs) {
    if (desde != null && !t.fecha.isAfter(desde)) continue;
    if (t.categoria != null && excluidas.contains(t.categoria)) continue;
    if (t.esEntrada) {
      total += t.montoBs;
    } else if (t.esSalida) {
      total -= t.montoBs;
    }
    total -= t.comisionBs ?? 0;
  }
  return total;
}

/// Dinero disponible: saldo base + movimientos con fecha posterior a `saldo_fecha`.
/// Siempre en Bs. Devuelve null si el usuario aún no fijó un saldo.
final dineroDisponibleProvider = Provider.autoDispose<AsyncValue<double?>>((
  ref,
) {
  final asyncTx = ref.watch(todasLasTransaccionesProvider);
  final asyncCfg = ref.watch(configuracionProvider);
  final excluidas = ref.watch(categoriasExcluidasProvider);
  if (asyncTx.isLoading || asyncCfg.isLoading) return const AsyncLoading();
  final err = asyncTx.error ?? asyncCfg.error;
  if (err != null) return AsyncError(err, StackTrace.current);

  final cfg = asyncCfg.value;
  final base = cfg?.saldoBase;
  if (base == null) return const AsyncData(null);

  final total = calcularDisponible(
    base,
    cfg?.saldoFecha,
    asyncTx.value ?? const [],
    excluidas,
  );
  return AsyncData(total);
});

/// Resumen del mes seleccionado, en la moneda elegida.
final resumenMesProvider = Provider.autoDispose<AsyncValue<ResumenMes>>((ref) {
  final asyncTx = ref.watch(transaccionesDelMesProvider);
  final moneda = ref.watch(monedaProvider);
  final catalogo = ref.watch(mapaCategoriasProvider);
  // La categoría de ahorro es la de la meta de ahorro (si está configurada).
  final categoriaAhorro = ref
      .watch(configuracionProvider)
      .value
      ?.metaAhorroCategoria;
  return asyncTx.whenData(
    (tx) =>
        calcularResumen(tx, moneda, catalogo, categoriaAhorro: categoriaAhorro),
  );
});

/// Transacciones del mes anterior al seleccionado (para comparar totales).
final transaccionesMesAnteriorProvider =
    FutureProvider.autoDispose<List<Transaccion>>((ref) {
      final mesAnt = mesAnterior(ref.watch(mesSeleccionadoProvider));
      return ref.watch(transaccionRepositoryProvider).obtenerPorMes(mesAnt);
    });

/// Total gastado del mes anterior en la moneda elegida (o null si no se pudo).
/// Respeta las categorías "no contar" para que la comparación sea consistente.
final gastoMesAnteriorProvider = Provider.autoDispose<double?>((ref) {
  final async = ref.watch(transaccionesMesAnteriorProvider);
  final moneda = ref.watch(monedaProvider);
  final catalogo = ref.watch(mapaCategoriasProvider);
  final categoriaAhorro = ref
      .watch(configuracionProvider)
      .value
      ?.metaAhorroCategoria;
  final tx = async.value;
  if (tx == null) return null;
  var total = 0.0;
  for (final t in tx) {
    // Solo gasto real: el ahorro se excluye para comparar contra el mes actual.
    if (t.categoria != null && t.categoria == categoriaAhorro) continue;
    if (t.esSalida && cuentaEnEstadisticas(t, catalogo)) {
      total += valorEn(t, moneda);
    }
  }
  return total;
});

/// Progreso de la meta de ahorro del mes seleccionado. Null si no está configurada.
@immutable
class MetaAhorro {
  const MetaAhorro({
    required this.meta,
    required this.moneda,
    required this.categoria,
    required this.ahorrado,
  });

  final double meta;
  final MonedaApp moneda;
  final String categoria;
  final double ahorrado;

  bool get alcanzada => ahorrado >= meta;
  double get progreso => meta <= 0 ? 0 : (ahorrado / meta).clamp(0.0, 1.0);
  double get restante {
    final r = meta - ahorrado;
    return r < 0 ? 0 : r;
  }
}

final metaAhorroProvider = Provider.autoDispose<MetaAhorro?>((ref) {
  final cfg = ref.watch(configuracionProvider).value;
  final monto = cfg?.metaAhorro;
  final cat = cfg?.metaAhorroCategoria;
  if (monto == null || monto <= 0 || cat == null || cat.isEmpty) return null;

  final moneda = monedaDesde(cfg?.metaAhorroMoneda);
  final tx = ref.watch(transaccionesDelMesProvider).value ?? const [];
  var ahorrado = 0.0;
  for (final t in tx) {
    if (t.esSalida && t.categoria == cat) ahorrado += valorEn(t, moneda);
  }
  return MetaAhorro(
    meta: monto,
    moneda: moneda,
    categoria: cat,
    ahorrado: ahorrado,
  );
});

// ── Navegación de meses (formato yyyy-MM) ────────────────────────────────

String mesAnterior(String mes) {
  final p = mes.split('-');
  var y = int.parse(p[0]);
  var m = int.parse(p[1]) - 1;
  if (m < 1) {
    m = 12;
    y -= 1;
  }
  return '$y-${m.toString().padLeft(2, '0')}';
}

String mesSiguiente(String mes) {
  final p = mes.split('-');
  var y = int.parse(p[0]);
  var m = int.parse(p[1]) + 1;
  if (m > 12) {
    m = 1;
    y += 1;
  }
  return '$y-${m.toString().padLeft(2, '0')}';
}

String mesActualStr() {
  final n = DateTime.now();
  return '${n.year}-${n.month.toString().padLeft(2, '0')}';
}
