import 'package:control_de_gastos/features/ahorro/domain/bolsillo.dart';
import 'package:control_de_gastos/features/ahorro/presentation/bolsillos_providers.dart';
import 'package:flutter_test/flutter_test.dart';

Bolsillo _bolsillo(String id, String nombre, {String moneda = 'usdt'}) =>
    Bolsillo(id: id, nombre: nombre, moneda: moneda);

MovimientoAhorro _mov(
  String bolsilloId,
  double monto, {
  int dia = 1,
  String? nota,
}) => MovimientoAhorro(
  id: '$bolsilloId-$monto-$dia',
  bolsilloId: bolsilloId,
  fecha: DateTime(2026, 7, dia),
  monto: monto,
  nota: nota,
);

void main() {
  group('BolsilloConSaldo', () {
    test('el saldo es la suma de los movimientos', () {
      final b = BolsilloConSaldo(
        bolsillo: _bolsillo('1', 'Binance'),
        movimientos: [_mov('1', 250), _mov('1', 100, dia: 2)],
      );
      expect(b.saldo, 350);
      expect(b.aportado, 350);
      expect(b.retirado, 0);
    });

    test('un retiro (monto negativo) baja el saldo', () {
      final b = BolsilloConSaldo(
        bolsillo: _bolsillo('1', 'Binance'),
        movimientos: [_mov('1', 250), _mov('1', -50, dia: 2)],
      );
      expect(b.saldo, 200);
      expect(b.aportado, 250);
      expect(b.retirado, 50);
      expect(b.movimientos.last.esRetiro, isTrue);
    });

    test('sin movimientos el saldo es cero', () {
      final b = BolsilloConSaldo(
        bolsillo: _bolsillo('1', 'Físico'),
        movimientos: const [],
      );
      expect(b.saldo, 0);
    });
  });

  group('armarAhorro', () {
    test('reparte los movimientos en su bolsillo', () {
      final ahorro = armarAhorro(
        [_bolsillo('1', 'Físico'), _bolsillo('2', 'Binance')],
        [_mov('1', 120), _mov('2', 250), _mov('2', -50, dia: 3)],
      );

      expect(ahorro.bolsillos.length, 2);
      expect(ahorro.bolsillos[0].saldo, 120);
      expect(ahorro.bolsillos[1].saldo, 200);
    });

    test('un bolsillo sin movimientos queda en cero, no se pierde', () {
      final ahorro = armarAhorro(
        [_bolsillo('1', 'Físico'), _bolsillo('2', 'Binance')],
        [_mov('2', 250)],
      );

      expect(ahorro.bolsillos.length, 2);
      expect(ahorro.bolsillos[0].saldo, 0);
      expect(ahorro.bolsillos[0].movimientos, isEmpty);
    });

    test('ignora movimientos de un bolsillo que ya no está', () {
      final ahorro = armarAhorro(
        [_bolsillo('1', 'Físico')],
        [_mov('1', 120), _mov('9', 999)],
      );

      expect(ahorro.bolsillos.single.saldo, 120);
      expect(ahorro.movimientos.length, 1);
    });

    test('sin bolsillos, el ahorro está vacío', () {
      final ahorro = armarAhorro(const [], const []);
      expect(ahorro.vacio, isTrue);
      expect(ahorro.totalPorMoneda, isEmpty);
    });
  });

  group('Ahorro', () {
    test('suma los saldos de la misma moneda en un solo total', () {
      final ahorro = armarAhorro(
        [_bolsillo('1', 'Físico'), _bolsillo('2', 'Binance')],
        [_mov('1', 120), _mov('2', 250)],
      );

      final totales = ahorro.totalPorMoneda;
      expect(totales.length, 1);
      expect(totales[MonedaAhorro.usdt], 370);
    });

    test('no mezcla monedas distintas: un subtotal por cada una', () {
      final ahorro = armarAhorro(
        [
          _bolsillo('1', 'Físico', moneda: 'usd'),
          _bolsillo('2', 'Binance', moneda: 'usdt'),
          _bolsillo('3', 'Caja', moneda: 'eur'),
        ],
        [_mov('1', 120), _mov('2', 250), _mov('3', 40)],
      );

      final totales = ahorro.totalPorMoneda;
      expect(totales.length, 3);
      expect(totales[MonedaAhorro.usd], 120);
      expect(totales[MonedaAhorro.usdt], 250);
      expect(totales[MonedaAhorro.eur], 40);
    });

    test('los movimientos se ordenan del más reciente al más antiguo', () {
      final ahorro = armarAhorro(
        [_bolsillo('1', 'Físico'), _bolsillo('2', 'Binance')],
        [_mov('1', 10, dia: 5), _mov('2', 20, dia: 20), _mov('1', 30, dia: 12)],
      );

      final fechas = ahorro.movimientos.map((m) => m.fecha.day).toList();
      expect(fechas, [20, 12, 5]);
    });

    test('resuelve el nombre y la moneda del bolsillo de un movimiento', () {
      final ahorro = armarAhorro(
        [_bolsillo('1', 'Binance', moneda: 'usdt')],
        [_mov('1', 250)],
      );

      expect(ahorro.nombreDe('1'), 'Binance');
      expect(ahorro.monedaDe('1'), MonedaAhorro.usdt);
      // Un id desconocido no revienta: cae en el marcador neutro.
      expect(ahorro.nombreDe('999'), '—');
    });

    test('sinMovimientos distingue "hay bolsillos" de "hay saldo"', () {
      final recien = armarAhorro([_bolsillo('1', 'Físico')], const []);
      expect(recien.vacio, isFalse);
      expect(recien.sinMovimientos, isTrue);

      final conSaldo = armarAhorro([_bolsillo('1', 'Físico')], [_mov('1', 10)]);
      expect(conSaldo.sinMovimientos, isFalse);
    });
  });

  group('MonedaAhorro', () {
    test('usdt es el valor por defecto ante un código desconocido o nulo', () {
      expect(monedaAhorroDesde(null), MonedaAhorro.usdt);
      expect(monedaAhorroDesde('cripto'), MonedaAhorro.usdt);
      expect(monedaAhorroDesde('usdt'), MonedaAhorro.usdt);
    });

    test('mapea los códigos guardados en la BD', () {
      expect(monedaAhorroDesde('usd'), MonedaAhorro.usd);
      expect(monedaAhorroDesde('eur'), MonedaAhorro.eur);
      expect(monedaAhorroDesde('bs'), MonedaAhorro.bs);
    });

    test('cada moneda tiene su símbolo', () {
      expect(simboloAhorro(MonedaAhorro.usdt), 'USDT');
      expect(simboloAhorro(MonedaAhorro.usd), r'$');
      expect(simboloAhorro(MonedaAhorro.eur), '€');
      expect(simboloAhorro(MonedaAhorro.bs), 'Bs.');
    });
  });
}
