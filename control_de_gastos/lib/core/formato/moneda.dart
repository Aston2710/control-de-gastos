// Formato de moneda venezolano: `Bs. 1.234,56` (punto para miles, coma decimal).

String _agruparMiles(String entero) {
  final buf = StringBuffer();
  for (var i = 0; i < entero.length; i++) {
    if (i > 0 && (entero.length - i) % 3 == 0) buf.write('.');
    buf.write(entero[i]);
  }
  return buf.toString();
}

String _fmt(double valor, int decimales) {
  final negativo = valor < 0;
  final fijo = valor.abs().toStringAsFixed(decimales);
  final partes = fijo.split('.');
  final entero = _agruparMiles(partes[0]);
  final texto = decimales > 0 ? '$entero,${partes[1]}' : entero;
  return negativo ? '-$texto' : texto;
}

String formatearBs(double valor, {int decimales = 2}) =>
    'Bs. ${_fmt(valor, decimales)}';

/// Dólar BCV (la tasa ya viene calculada del backend; no se recalcula).
String formatearUsd(double valor, {int decimales = 2}) =>
    '\$ ${_fmt(valor, decimales)}';

/// Euro BCV.
String formatearEur(double valor, {int decimales = 2}) =>
    '€ ${_fmt(valor, decimales)}';

/// USDT (el dólar de Binance). No tiene tasa BCV: se muestra tal cual.
String formatearUsdt(double valor, {int decimales = 2}) =>
    'USDT ${_fmt(valor, decimales)}';

/// Formatea un monto con un símbolo arbitrario, sin conversión de tasa.
/// Lo usan los bolsillos de ahorro, que llevan su propia moneda.
String formatearConSimbolo(double valor, String simbolo, {int decimales = 2}) =>
    '$simbolo ${_fmt(valor, decimales)}';

/// Formatea según la moneda elegida: `true` = Bs, `false` = $ BCV.
String formatearMoneda(double valor, {required bool enBs, int decimales = 2}) =>
    enBs
    ? formatearBs(valor, decimales: decimales)
    : formatearUsd(valor, decimales: decimales);
