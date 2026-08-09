import 'package:control_de_gastos/core/formato/fecha.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatearFechaCorta', () {
    test('arma día, mes corto y año', () {
      expect(formatearFechaCorta(DateTime(2026, 7, 28)), '28 jul 2026');
    });

    test('acierta en los meses de los extremos (índice base 0)', () {
      expect(formatearFechaCorta(DateTime(2026, 1, 1)), '1 ene 2026');
      expect(formatearFechaCorta(DateTime(2026, 12, 31)), '31 dic 2026');
    });
  });

  group('formatearHora', () {
    test('rellena con cero a la izquierda', () {
      expect(formatearHora(DateTime(2026, 7, 28, 9, 5)), '09:05');
    });

    test('usa 24 horas', () {
      expect(formatearHora(DateTime(2026, 7, 28, 18, 14)), '18:14');
      expect(formatearHora(DateTime(2026, 7, 28)), '00:00');
    });
  });

  group('etiquetaMesCorta', () {
    test('convierte yyyy-MM al mes corto', () {
      expect(etiquetaMesCorta('2026-07'), 'jul');
      expect(etiquetaMesCorta('2026-01'), 'ene');
    });

    test('devuelve la entrada tal cual si no es un mes válido', () {
      expect(etiquetaMesCorta('2026'), '2026');
      expect(etiquetaMesCorta('2026-13'), '2026-13');
    });
  });
}
