import 'package:control_de_gastos/features/dashboard/presentation/dashboard_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MetaAhorro', () {
    MetaAhorro meta(double ahorrado) => MetaAhorro(
      meta: 170,
      moneda: MonedaApp.eur,
      categoria: 'Ahorro',
      ahorrado: ahorrado,
    );

    test('en progreso: calcula %, restante y no alcanzada', () {
      final m = meta(120);
      expect(m.alcanzada, isFalse);
      expect(m.restante, 50);
      expect(m.progreso, closeTo(120 / 170, 0.0001));
    });

    test('alcanzada: progreso tope 1.0 y sin restante', () {
      final m = meta(200);
      expect(m.alcanzada, isTrue);
      expect(m.progreso, 1.0);
      expect(m.restante, 0);
    });
  });
}
