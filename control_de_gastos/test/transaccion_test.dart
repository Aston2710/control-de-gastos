import 'package:control_de_gastos/features/transacciones/domain/transaccion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Transaccion.fromJson', () {
    test('parsea numeric como String y arma los campos', () {
      final json = <String, dynamic>{
        'id': 'e91ef1ff-0fa9-4a7a-98f5-c3bfdb68d850',
        'fecha': '2026-07-16T18:14:00+00:00',
        'tipo': 'enriquecimiento',
        'subtipo': 'pago_inmediato',
        'monto_bs': '1600.00', // numeric puede venir como String
        'tasa_dolar': '732.4787',
        'monto_usd': '2.1844',
        'comision_bs': '0.00',
        'referencia': '00254158',
        'banco_destino': 'BANCO DEL CARIBE, C.A. BANCO UNIV',
        'categoria': 'Sin categoría',
        'etiquetas': <dynamic>[],
        'mes_corte': '2026-07',
        'concepto': 'Yummy A',
        'contacto_destino': '04144415089',
      };

      final t = Transaccion.fromJson(json);

      expect(t.montoBs, 1600.0);
      expect(t.tasaDolar, closeTo(732.4787, 0.0001));
      expect(t.montoUsd, closeTo(2.1844, 0.0001));
      expect(t.etiquetas, isEmpty);
      expect(t.nombreLegible, 'Yummy A');
      expect(t.fecha.year, 2026);
      expect(t.fecha.month, 7);
      // 'enriquecimiento' se trata como salida en la UI.
      expect(t.esSalida, isTrue);
      expect(t.esEntrada, isFalse);
      // "Sin categoría" no cuenta como categorizada.
      expect(t.tieneCategoria, isFalse);
    });

    test('maneja montos numéricos y nulos', () {
      final t = Transaccion.fromJson(<String, dynamic>{
        'id': 'x',
        'fecha': '2026-07-01T00:00:00+00:00',
        'tipo': 'entrada',
        'monto_bs': 250, // número, no String
      });

      expect(t.montoBs, 250.0);
      expect(t.montoUsd, isNull);
      expect(t.etiquetas, isEmpty);
      expect(t.esEntrada, isTrue);
      expect(t.nombreLegible, 'Movimiento'); // sin concepto ni otros datos
    });
  });
}
