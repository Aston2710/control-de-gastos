import 'package:control_de_gastos/features/ahorro/domain/ahorro_total.dart';
import 'package:control_de_gastos/features/ahorro/presentation/ahorro_providers.dart';
import 'package:control_de_gastos/features/transacciones/domain/transaccion.dart';
import 'package:flutter_test/flutter_test.dart';

Transaccion _tx({
  required String tipo,
  required double montoBs,
  required double montoEur,
  String? categoria = 'Ahorro',
  DateTime? fecha,
  String? mesCorte,
  double? tasaEuro,
}) {
  final f = fecha ?? DateTime(2026, 7, 2);
  return Transaccion(
    id: 't-$tipo-$montoBs-${f.millisecondsSinceEpoch}',
    fecha: f,
    tipo: tipo,
    montoBs: montoBs,
    montoEur: montoEur,
    tasaEuro: tasaEuro,
    categoria: categoria,
    mesCorte: mesCorte ?? '${f.year}-${f.month.toString().padLeft(2, '0')}',
  );
}

AporteAhorro _aporte({
  required double bs,
  required double eur,
  required String mes,
  bool retiro = false,
}) {
  return AporteAhorro(
    id: '$mes-$eur',
    fecha: DateTime.parse('$mes-15T12:00:00Z'),
    montoBs: bs,
    montoEur: eur,
    montoUsd: 0,
    tasaEur: null,
    esRetiro: retiro,
    mes: mes,
  );
}

void main() {
  group('calcularAportes', () {
    test('toma solo la categoría de ahorro e ignora los rechazados', () {
      final txs = [
        _tx(tipo: 'salida', montoBs: 1000, montoEur: 10),
        _tx(tipo: 'salida', montoBs: 500, montoEur: 5, categoria: 'Novia'),
        _tx(tipo: 'salida', montoBs: 300, montoEur: 3, categoria: null),
        _tx(tipo: 'rechazado', montoBs: 999, montoEur: 9),
      ];

      final aportes = calcularAportes(txs, 'Ahorro', null);

      expect(aportes.length, 1);
      expect(aportes.single.montoEur, 10);
      expect(aportes.single.esRetiro, isFalse);
    });

    test('una entrada con la categoría de ahorro es un retiro y resta', () {
      final txs = [
        _tx(tipo: 'salida', montoBs: 1000, montoEur: 10),
        _tx(tipo: 'entrada', montoBs: 400, montoEur: 4),
      ];

      final aportes = calcularAportes(txs, 'Ahorro', null);
      final retiro = aportes.firstWhere((a) => a.esRetiro);

      expect(aportes.length, 2);
      expect(retiro.eurConSigno, -4);
      expect(retiro.bsConSigno, -400);

      final total = AhorroTotal(baseEur: 0, aportes: aportes);
      expect(total.totalEur, 6); // 10 − 4
      expect(total.costoBs, 600); // 1000 − 400
    });

    test('con ancla de fecha descarta los aportes anteriores', () {
      final txs = [
        _tx(
          tipo: 'salida',
          montoBs: 1000,
          montoEur: 10,
          fecha: DateTime(2026, 5, 10),
        ),
        _tx(
          tipo: 'salida',
          montoBs: 2000,
          montoEur: 20,
          fecha: DateTime(2026, 7, 10),
        ),
      ];

      final aportes = calcularAportes(txs, 'Ahorro', DateTime(2026, 6, 1));

      expect(aportes.length, 1);
      expect(aportes.single.montoEur, 20);
    });

    test('sin ancla (null) cuenta todo el historial', () {
      final txs = [
        _tx(
          tipo: 'salida',
          montoBs: 1000,
          montoEur: 10,
          fecha: DateTime(2026, 5, 10),
        ),
        _tx(
          tipo: 'salida',
          montoBs: 2000,
          montoEur: 20,
          fecha: DateTime(2026, 7, 10),
        ),
      ];

      expect(calcularAportes(txs, 'Ahorro', null).length, 2);
    });
  });

  group('AhorroTotal', () {
    test('suma la base declarada al total pero no a lo aportado', () {
      final total = AhorroTotal(
        baseEur: 100,
        aportes: [_aporte(bs: 1000, eur: 10, mes: '2026-07')],
      );

      expect(total.totalEur, 110);
      expect(total.aportadoEur, 10);
      expect(total.costoBs, 1000);
      expect(total.gananciaParcial, isTrue);
    });

    test('sin tasa no inventa valorización: todo null', () {
      final total = AhorroTotal(
        baseEur: 0,
        aportes: [_aporte(bs: 1000, eur: 10, mes: '2026-07')],
      );

      expect(total.valorHoyBs, isNull);
      expect(total.valorHoyUsd, isNull);
      expect(total.gananciaBs, isNull);
      expect(total.gananciaPct, isNull);
    });

    test('con tasa calcula valor de hoy y ganancia frente al bolívar', () {
      final total = AhorroTotal(
        baseEur: 0,
        aportes: [_aporte(bs: 1000, eur: 10, mes: '2026-07')],
        tasaEurHoy: 150,
        tasaUsdHoy: 100,
      );

      expect(total.valorHoyBs, 1500); // 10 € × 150
      expect(total.valorHoyUsd, 15); // 1500 Bs ÷ 100
      expect(total.gananciaBs, 500); // 1500 − 1000
      expect(total.gananciaPct, closeTo(50, 0.0001));
    });

    test('la ganancia excluye la base, que no tiene costo conocido', () {
      final total = AhorroTotal(
        baseEur: 100,
        aportes: [_aporte(bs: 1000, eur: 10, mes: '2026-07')],
        tasaEurHoy: 150,
      );

      // El total incluye la base…
      expect(total.valorHoyBs, 16500); // 110 € × 150
      // …pero la ganancia solo compara los 10 € aportados contra su costo.
      expect(total.valorAportadoHoyBs, 1500);
      expect(total.gananciaBs, 500);
    });

    test('sin aportes con costo no hay ganancia que mostrar', () {
      const total = AhorroTotal(baseEur: 100, aportes: [], tasaEurHoy: 150);

      expect(total.totalEur, 100);
      expect(total.gananciaBs, isNull);
      expect(total.gananciaPct, isNull);
      expect(total.vacio, isFalse); // hay base declarada
    });

    test('vacio solo si no hay base ni aportes', () {
      const total = AhorroTotal(baseEur: 0, aportes: []);
      expect(total.vacio, isTrue);
    });

    test('porMes agrupa y ordena del mes más antiguo al más reciente', () {
      final total = AhorroTotal(
        baseEur: 0,
        aportes: [
          _aporte(bs: 3000, eur: 30, mes: '2026-07'),
          _aporte(bs: 1000, eur: 10, mes: '2026-05'),
          _aporte(bs: 2000, eur: 20, mes: '2026-07'),
        ],
      );

      final meses = total.porMes;

      expect(meses.map((m) => m.mes).toList(), ['2026-05', '2026-07']);
      expect(meses.first.eur, 10);
      expect(meses.first.aportes, 1);
      expect(meses.last.eur, 50); // 30 + 20
      expect(meses.last.aportes, 2);
    });

    test('promedio y mejor mes se calculan sobre los meses con aportes', () {
      final total = AhorroTotal(
        baseEur: 0,
        aportes: [
          _aporte(bs: 1000, eur: 10, mes: '2026-05'),
          _aporte(bs: 5000, eur: 50, mes: '2026-06'),
        ],
      );

      expect(total.promedioMensualEur, 30); // 60 € ÷ 2 meses
      expect(total.mejorMes?.mes, '2026-06');
      expect(total.mejorMes?.eur, 50);
    });

    test('un retiro neto resta del mes sin romper la composición', () {
      final total = AhorroTotal(
        baseEur: 0,
        aportes: [
          _aporte(bs: 1000, eur: 10, mes: '2026-06'),
          _aporte(bs: 400, eur: 4, mes: '2026-06', retiro: true),
        ],
      );

      expect(total.porMes.single.eur, 6);
      expect(total.totalEur, 6);
    });
  });

  group('datos reales de la cuenta (jul 2026)', () {
    // Los 7 aportes registrados entre el 22-may y el 13-jul de 2026.
    final reales = <AporteAhorro>[
      _aporte(bs: 7000.00, eur: 11.47, mes: '2026-05'),
      _aporte(bs: 11370.31, eur: 18.47, mes: '2026-05'),
      _aporte(bs: 38894.59, eur: 60.00, mes: '2026-06'),
      _aporte(bs: 31110.67, eur: 43.92, mes: '2026-06'),
      _aporte(bs: 38150.00, eur: 52.37, mes: '2026-07'),
      _aporte(bs: 20000.00, eur: 26.21, mes: '2026-07'),
      _aporte(bs: 36067.28, eur: 43.77, mes: '2026-07'),
    ];

    test('acumulado, costo y ganancia a la tasa € BCV del 20-jul', () {
      final total = AhorroTotal(
        baseEur: 0,
        aportes: reales,
        tasaEurHoy: 843.20,
        tasaUsdHoy: 736.93,
      );

      expect(total.totalEur, closeTo(256.21, 0.01));
      expect(total.costoBs, closeTo(182592.85, 0.01));
      expect(total.valorHoyBs, closeTo(216036.27, 0.5));
      expect(total.gananciaBs, closeTo(33443.42, 0.5));
      expect(total.gananciaPct, closeTo(18.32, 0.05));
      // En dólares está casi plano: la ganancia es contra el bolívar.
      expect(total.valorHoyUsd, closeTo(293.16, 0.1));
    });

    test('composición por mes: mayo parcial, julio el más alto', () {
      final total = AhorroTotal(baseEur: 0, aportes: reales);
      final meses = total.porMes;

      expect(meses.length, 3);
      expect(meses[0].eur, closeTo(29.94, 0.01)); // may (mes parcial)
      expect(meses[1].eur, closeTo(103.92, 0.01)); // jun
      expect(meses[2].eur, closeTo(122.35, 0.01)); // jul
      expect(total.mejorMes?.mes, '2026-07');
    });
  });
}
