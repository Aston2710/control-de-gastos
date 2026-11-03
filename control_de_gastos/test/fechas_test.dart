import 'package:control_de_gastos/core/json/num_parsers.dart';
import 'package:control_de_gastos/features/ajustes/domain/configuracion.dart';
import 'package:control_de_gastos/features/dashboard/presentation/dashboard_providers.dart';
import 'package:control_de_gastos/features/transacciones/domain/transaccion.dart';
import 'package:flutter_test/flutter_test.dart';

Transaccion _tx(String fechaUtc, String tipo, double monto, double comision) =>
    Transaccion.fromJson({
      'id': fechaUtc,
      'fecha': fechaUtc,
      'tipo': tipo,
      'monto_bs': monto,
      'comision_bs': comision,
    });

void main() {
  group('fechas de Supabase', () {
    test('se leen en hora local, mismo instante', () {
      final f = toFechaLocal('2026-11-02T02:27:32+00:00');
      expect(f.isUtc, isFalse);
      expect(f.isAtSameMomentAs(DateTime.utc(2026, 11, 2, 2, 27, 32)), isTrue);
      expect(toFechaLocalNullable(null), isNull);
    });

    test('la transacción expone la fecha en hora local', () {
      final t = _tx('2026-11-02T02:27:32+00:00', 'salida', 1, 0);
      expect(t.fecha.isUtc, isFalse);
      expect(t.fecha, DateTime.utc(2026, 11, 2, 2, 27, 32).toLocal());
    });

    test('al enviar, una hora local conserva el instante (va con zona)', () {
      final local = DateTime(2026, 11, 1, 23, 54);
      final enviado = fechaParaSupabase(local);
      expect(enviado.endsWith('Z'), isTrue);
      expect(DateTime.parse(enviado).isAtSameMomentAs(local), isTrue);
    });
  });

  group('dinero disponible (caso real del 1-nov)', () {
    // Pagos de esa noche, en UTC tal como los guarda Supabase.
    final txs = [
      _tx('2026-11-02T02:26:40+00:00', 'entrada', 3000, 0),
      _tx('2026-11-02T02:27:32+00:00', 'salida', 8548.82, 25.65),
      _tx('2026-11-02T02:47:01+00:00', 'salida', 12800.99, 38.40),
      _tx('2026-11-02T03:25:06+00:00', 'salida', 10000, 30),
    ];

    test('declarado después de los pagos: el saldo es lo declarado', () {
      // Declaró 4.332,39 Bs a las 23:54 de Venezuela = 03:54 UTC.
      final cfg = Configuracion.fromJson({
        'id': 'c',
        'saldo_base': 4332.39,
        'saldo_fecha': fechaParaSupabase(DateTime.utc(2026, 11, 2, 3, 54)),
      });
      final total = calcularDisponible(
        cfg.saldoBase!,
        cfg.saldoFecha,
        txs,
        const {},
      );
      expect(total, closeTo(4332.39, 0.001));
    });

    test('con la hora corrida 4 horas (el error) se restaban de nuevo', () {
      // Así quedaba guardado antes: 23:54 local enviado sin zona = 23:54 UTC.
      final total = calcularDisponible(
        4332.39,
        DateTime.utc(2026, 11, 1, 23, 54),
        txs,
        const {},
      );
      expect(total, closeTo(4332.39 - 28443.86, 0.01));
    });
  });
}
