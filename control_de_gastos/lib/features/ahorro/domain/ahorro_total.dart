import 'package:flutter/foundation.dart';

/// Un aporte al ahorro (o un retiro): una transacción con la categoría de ahorro.
///
/// El ahorro se modela como una **segunda cuenta**: transferir Bs del banco a la
/// reserva no es un gasto, es un traspaso. Por eso el aporte guarda tanto lo que
/// costó en Bs como los euros que representó a la tasa BCV de ese día.
@immutable
class AporteAhorro {
  const AporteAhorro({
    required this.id,
    required this.fecha,
    required this.montoBs,
    required this.montoEur,
    required this.montoUsd,
    required this.tasaEur,
    required this.esRetiro,
    required this.mes,
  });

  final String id;
  final DateTime fecha;
  final double montoBs;
  final double montoEur;
  final double montoUsd;

  /// Tasa € BCV del día del aporte. Null si el backend no la registró.
  final double? tasaEur;

  /// `true` si es una entrada con la categoría de ahorro: sacaste de la reserva.
  final bool esRetiro;

  /// Mes de corte en formato `yyyy-MM`.
  final String mes;

  /// Euros con signo: los retiros restan de la reserva.
  double get eurConSigno => esRetiro ? -montoEur : montoEur;

  /// Bolívares con signo: un retiro devuelve dinero a la cuenta.
  double get bsConSigno => esRetiro ? -montoBs : montoBs;
}

/// Los aportes de un mes, para la barra de composición del total.
@immutable
class AhorroMes {
  const AhorroMes({
    required this.mes,
    required this.eur,
    required this.bs,
    required this.aportes,
  });

  final String mes;
  final double eur;
  final double bs;
  final int aportes;
}

/// Ahorro total acumulado: la "segunda cuenta".
///
/// La unidad de referencia es el **€ BCV**. No porque la reserva sean euros
/// necesariamente (suele ser $ o USDT), sino porque la tasa € BCV es la que más
/// se acerca a la tasa real de compra. Bs y $ se muestran solo como conversión.
@immutable
class AhorroTotal {
  const AhorroTotal({
    required this.baseEur,
    required this.aportes,
    this.tasaEurHoy,
    this.tasaUsdHoy,
  });

  /// Euros declarados a mano que ya existían antes de que la app tuviera
  /// historial. No tienen costo en Bs conocido, por eso quedan fuera del
  /// cálculo de ganancia.
  final double baseEur;

  /// Aportes y retiros registrados (más recientes primero).
  final List<AporteAhorro> aportes;

  /// Tasas BCV de hoy. Null si no se pudieron consultar.
  final double? tasaEurHoy;
  final double? tasaUsdHoy;

  /// Euros aportados vía transacciones registradas (sin la base).
  double get aportadoEur =>
      aportes.fold(0.0, (suma, a) => suma + a.eurConSigno);

  /// Total acumulado en €: base + aportes − retiros.
  double get totalEur => baseEur + aportadoEur;

  /// Lo que costó en Bs. Solo de los aportes registrados: la base se declaró a
  /// mano y no sabemos a qué precio se compró.
  double get costoBs => aportes.fold(0.0, (suma, a) => suma + a.bsConSigno);

  /// Valor de todo el ahorro hoy, en Bs. Null si falta la tasa.
  double? get valorHoyBs {
    final t = tasaEurHoy;
    return t == null ? null : totalEur * t;
  }

  /// Valor en $ de hoy. Cruza € BCV → Bs → $ BCV. Null si falta alguna tasa.
  double? get valorHoyUsd {
    final bs = valorHoyBs;
    final u = tasaUsdHoy;
    if (bs == null || u == null || u == 0) return null;
    return bs / u;
  }

  /// Valor de hoy solo de lo aportado, comparable contra [costoBs].
  double? get valorAportadoHoyBs {
    final t = tasaEurHoy;
    return t == null ? null : aportadoEur * t;
  }

  /// Cuántos Bs ganó la reserva frente a lo que costó, por la devaluación.
  /// Null si falta la tasa o si no hay aportes con costo conocido.
  double? get gananciaBs {
    final valor = valorAportadoHoyBs;
    if (valor == null || costoBs <= 0) return null;
    return valor - costoBs;
  }

  /// La misma ganancia en porcentaje.
  double? get gananciaPct {
    final g = gananciaBs;
    if (g == null || costoBs <= 0) return null;
    return g / costoBs * 100;
  }

  /// `true` si hay una base declarada que no tiene costo en Bs conocido, y por
  /// tanto la ganancia solo cubre una parte del total.
  bool get gananciaParcial => baseEur > 0;

  bool get vacio => aportes.isEmpty && baseEur == 0;

  /// Composición del total por mes, del más antiguo al más reciente.
  /// Alimenta la barra segmentada de la tarjeta.
  List<AhorroMes> get porMes {
    final eur = <String, double>{};
    final bs = <String, double>{};
    final n = <String, int>{};
    for (final a in aportes) {
      eur[a.mes] = (eur[a.mes] ?? 0) + a.eurConSigno;
      bs[a.mes] = (bs[a.mes] ?? 0) + a.bsConSigno;
      n[a.mes] = (n[a.mes] ?? 0) + 1;
    }
    final meses = eur.keys.toList()..sort();
    return [
      for (final m in meses)
        AhorroMes(mes: m, eur: eur[m]!, bs: bs[m]!, aportes: n[m]!),
    ];
  }

  /// Promedio ahorrado por mes con aportes. 0 si no hay ninguno.
  double get promedioMensualEur {
    final meses = porMes;
    if (meses.isEmpty) return 0;
    return aportadoEur / meses.length;
  }

  /// El mes con más ahorro, o null si no hay aportes.
  AhorroMes? get mejorMes {
    final meses = porMes;
    if (meses.isEmpty) return null;
    return meses.reduce((a, b) => b.eur > a.eur ? b : a);
  }
}
