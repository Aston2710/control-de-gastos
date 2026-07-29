import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../dashboard/presentation/dashboard_providers.dart';
import '../../transacciones/domain/transaccion.dart';
import '../../transacciones/presentation/transacciones_providers.dart';
import '../domain/ahorro_total.dart';

/// Las dos cuentas que maneja la app. El inicio muestra una a la vez.
enum CuentaVista {
  /// Flujo de caja del banco, en Bs y por mes.
  banco,

  /// Reserva acumulada, en € y sobre todo el historial.
  ahorro,
}

/// Cuenta que se está viendo en el inicio. Arranca siempre en el banco: el
/// ahorro es consulta ocasional, no la vista por defecto.
final cuentaVistaProvider = StateProvider<CuentaVista>(
  (ref) => CuentaVista.banco,
);

/// Cambia de cuenta. Lo usan el selector del inicio y el long-press de la
/// tarjeta de meta de ahorro.
void verCuenta(WidgetRef ref, CuentaVista cuenta) =>
    ref.read(cuentaVistaProvider.notifier).state = cuenta;

/// Categoría que cuenta como ahorro.
///
/// Hoy se reutiliza la de la meta (`meta_ahorro_categoria`), que ya es la que
/// `calcularResumen` usa para separar el ahorro del gasto real. Cuando la meta
/// pase a ser por mes (fase D), este provider es el único punto a cambiar.
final categoriaAhorroProvider = Provider.autoDispose<String?>((ref) {
  final cat = ref.watch(configuracionProvider).value?.metaAhorroCategoria;
  return (cat == null || cat.isEmpty) ? null : cat;
});

/// Extrae los aportes (y retiros) de ahorro del historial completo.
///
/// - Solo transacciones con [categoria]; el flag `contarEnEstadisticas` se
///   ignora a propósito, igual que en la meta de ahorro.
/// - Si hay [desde] (el ancla `ahorro_fecha`), descarta lo anterior para no
///   contar dos veces lo que ya está declarado en la base.
/// - Los `rechazado` no cuentan: ese dinero nunca salió.
List<AporteAhorro> calcularAportes(
  List<Transaccion> txs,
  String categoria,
  DateTime? desde,
) {
  final out = <AporteAhorro>[];
  for (final t in txs) {
    if (t.categoria != categoria) continue;
    if (t.esRechazado) continue;
    if (desde != null && !t.fecha.isAfter(desde)) continue;
    out.add(
      AporteAhorro(
        id: t.id,
        fecha: t.fecha,
        montoBs: t.montoBs,
        montoEur: t.montoEur ?? 0,
        montoUsd: t.montoUsd ?? 0,
        tasaEur: t.tasaEuro,
        esRetiro: t.esEntrada,
        mes: t.mesCorte ?? _mesDe(t.fecha),
      ),
    );
  }
  return out;
}

String _mesDe(DateTime f) => '${f.year}-${f.month.toString().padLeft(2, '0')}';

/// Ahorro total acumulado sobre **todo** el historial (no depende del mes
/// seleccionado: es patrimonio, no flujo del mes).
final ahorroTotalProvider = Provider.autoDispose<AsyncValue<AhorroTotal>>((
  ref,
) {
  final asyncTx = ref.watch(todasLasTransaccionesProvider);
  final asyncCfg = ref.watch(configuracionProvider);
  // Las tasas son opcionales: sin ellas se muestra el € y se oculta la
  // valorización, en vez de inventar números.
  final tasas = ref.watch(tasasActualesProvider).value;

  if (asyncTx.isLoading || asyncCfg.isLoading) return const AsyncLoading();
  final err = asyncTx.error ?? asyncCfg.error;
  if (err != null) return AsyncError(err, StackTrace.current);

  final cfg = asyncCfg.value;
  final categoria = ref.watch(categoriaAhorroProvider);
  final base = cfg?.ahorroBaseEur ?? 0;

  return AsyncData(
    AhorroTotal(
      baseEur: base,
      aportes: categoria == null
          ? const []
          : calcularAportes(
              asyncTx.value ?? const [],
              categoria,
              cfg?.ahorroFecha,
            ),
      tasaEurHoy: tasas?.eur,
      tasaUsdHoy: tasas?.usd,
    ),
  );
});
