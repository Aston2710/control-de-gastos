import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/json/num_parsers.dart';

part 'bolsillo.freezed.dart';
part 'bolsillo.g.dart';

/// Moneda en la que se lleva un bolsillo de ahorro.
///
/// `usdt` es el dólar de Binance. No se convierte a Bs: los saldos del ahorro
/// se muestran tal cual, sin tasa (decisión del usuario).
enum MonedaAhorro { usdt, usd, eur, bs }

/// Convierte el código guardado en la BD a [MonedaAhorro]. USDT por defecto.
MonedaAhorro monedaAhorroDesde(String? codigo) => switch (codigo) {
  'usd' => MonedaAhorro.usd,
  'eur' => MonedaAhorro.eur,
  'bs' => MonedaAhorro.bs,
  _ => MonedaAhorro.usdt,
};

/// Etiqueta corta para mostrar junto al monto.
String simboloAhorro(MonedaAhorro m) => switch (m) {
  MonedaAhorro.usdt => 'USDT',
  MonedaAhorro.usd => '\$',
  MonedaAhorro.eur => '€',
  MonedaAhorro.bs => 'Bs.',
};

/// Un lugar donde está guardado el ahorro: efectivo, Binance, otro exchange…
///
/// El saldo NO se guarda: se deriva de la suma de sus movimientos, así no puede
/// quedar desincronizado.
@freezed
abstract class Bolsillo with _$Bolsillo {
  const Bolsillo._();

  const factory Bolsillo({
    required String id,
    required String nombre,
    @Default('usdt') String moneda,
    @Default(0) int orden,
    @Default(false) bool archivado,
  }) = _Bolsillo;

  factory Bolsillo.fromJson(Map<String, dynamic> json) =>
      _$BolsilloFromJson(json);

  MonedaAhorro get monedaAhorro => monedaAhorroDesde(moneda);
}

/// Un aporte o retiro del ahorro.
///
/// [monto] positivo = aporte (entra), negativo = retiro (sale). Va en la moneda
/// del bolsillo al que pertenece.
@freezed
abstract class MovimientoAhorro with _$MovimientoAhorro {
  const MovimientoAhorro._();

  const factory MovimientoAhorro({
    required String id,
    @JsonKey(name: 'bolsillo_id') required String bolsilloId,
    @JsonKey(fromJson: toFechaLocal) required DateTime fecha,
    @JsonKey(fromJson: toDoubleNonNull) required double monto,
    String? nota,
  }) = _MovimientoAhorro;

  factory MovimientoAhorro.fromJson(Map<String, dynamic> json) =>
      _$MovimientoAhorroFromJson(json);

  bool get esRetiro => monto < 0;
}
