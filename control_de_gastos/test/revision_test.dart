import 'package:control_de_gastos/features/transacciones/domain/revision.dart';
import 'package:control_de_gastos/features/transacciones/domain/transaccion.dart';
import 'package:flutter_test/flutter_test.dart';

final _corte = DateTime.utc(2026, 11, 1);

Transaccion _tx(
  String id, {
  String tipo = 'salida',
  String? subtipo = 'enviado',
  String? categoria,
  DateTime? creadoEn,
  String? contacto,
  String? comercio,
  String? origen,
  List<String> etiquetas = const [],
}) => Transaccion(
  id: id,
  fecha: creadoEn ?? DateTime.utc(2026, 11, 2),
  creadoEn: creadoEn ?? DateTime.utc(2026, 11, 2),
  tipo: tipo,
  subtipo: subtipo,
  montoBs: 100,
  categoria: categoria,
  contactoDestino: contacto,
  comercio: comercio,
  celularOrigen: origen,
  etiquetas: etiquetas,
);

void main() {
  group('necesitaRevision', () {
    test('entra un pago nuevo sin categoría', () {
      expect(necesitaRevision(_tx('a'), _corte), isTrue);
      expect(
        necesitaRevision(_tx('b', categoria: 'Sin categoría'), _corte),
        isTrue,
      );
    });

    test('las entradas también entran', () {
      expect(
        necesitaRevision(
          _tx('a', tipo: 'entrada', subtipo: 'recibido'),
          _corte,
        ),
        isTrue,
      );
    });

    test('queda fuera lo anterior al corte', () {
      final viejo = _tx('a', creadoEn: DateTime.utc(2026, 10, 30));
      expect(necesitaRevision(viejo, _corte), isFalse);
    });

    test('quedan fuera categorizados, rechazados y manuales', () {
      expect(necesitaRevision(_tx('a', categoria: 'Novia'), _corte), isFalse);
      expect(
        necesitaRevision(
          _tx('b', tipo: 'rechazado', subtipo: 'rechazado'),
          _corte,
        ),
        isFalse,
      );
      expect(
        necesitaRevision(
          _tx('c', tipo: 'entrada', subtipo: null, etiquetas: ['manual']),
          _corte,
        ),
        isFalse,
      );
    });

    test('pendientesDeRevision ordena del más reciente al más viejo', () {
      final lista = pendientesDeRevision([
        _tx('viejo', creadoEn: DateTime.utc(2026, 11, 2)),
        _tx('nuevo', creadoEn: DateTime.utc(2026, 11, 5)),
        _tx('hecho', categoria: 'GIM'),
      ], _corte);
      expect(lista.map((t) => t.id), ['nuevo', 'viejo']);
    });
  });

  group('sugerenciasCategoria', () {
    test('número enmascarado: compara por terminación y ordena por uso', () {
      final historial = [
        _tx('1', contacto: '04144415089', categoria: 'Novia'),
        _tx('2', contacto: '****-*****89', categoria: 'Novia'),
        _tx('3', contacto: '04144415089', categoria: 'GIM'),
        _tx('4', contacto: '04140000011', categoria: 'Otro'),
      ];
      final s = sugerenciasCategoria(
        _tx('x', contacto: '****-*****89'),
        historial,
      );
      expect(s.porTerminacion, isTrue);
      expect(s.terminacionCompartida, isFalse);
      expect(s.items.map((e) => e.categoria), ['Novia', 'GIM']);
      expect(s.items.first.veces, 2);
    });

    test('avisa si varios números completos comparten la terminación', () {
      final historial = [
        _tx('1', contacto: '04141111175', categoria: 'A'),
        _tx('2', contacto: '04242222275', categoria: 'B'),
      ];
      final s = sugerenciasCategoria(
        _tx('x', contacto: '****-*****75'),
        historial,
      );
      expect(s.terminacionCompartida, isTrue);
      expect(s.items, hasLength(2));
    });

    test('número completo: coincidencia exacta, no por terminación', () {
      final historial = [
        _tx('1', contacto: '04144415089', categoria: 'Novia'),
        _tx('2', contacto: '04120000089', categoria: 'Otro'),
      ];
      final s = sugerenciasCategoria(
        _tx('x', subtipo: 'transferencia', contacto: '04144415089'),
        historial,
      );
      expect(s.porTerminacion, isFalse);
      expect(s.items.map((e) => e.categoria), ['Novia']);
    });

    test('tarjeta: coincide por comercio sin importar mayúsculas', () {
      final historial = [
        _tx('1', subtipo: 'tarjeta', comercio: 'FARMATODO', categoria: 'Salud'),
      ];
      final s = sugerenciasCategoria(
        _tx('x', subtipo: 'tarjeta', comercio: 'Farmatodo'),
        historial,
      );
      expect(s.items.single.categoria, 'Salud');
    });

    test('entrada: coincide por celular de origen', () {
      final historial = [
        _tx('1', tipo: 'entrada', origen: '04125067692', categoria: 'propio'),
      ];
      final s = sugerenciasCategoria(
        _tx('x', tipo: 'entrada', origen: '04125067692'),
        historial,
      );
      expect(s.items.single.categoria, 'propio');
    });

    test('ignora el propio movimiento y los no categorizados', () {
      final historial = [
        _tx('x', contacto: '04144415089', categoria: 'Novia'),
        _tx('1', contacto: '04144415089'),
      ];
      final s = sugerenciasCategoria(
        _tx('x', contacto: '04144415089'),
        historial,
      );
      expect(s.isEmpty, isTrue);
    });
  });
}
