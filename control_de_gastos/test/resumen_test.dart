import 'package:control_de_gastos/features/categorias/domain/categoria.dart';
import 'package:control_de_gastos/features/dashboard/presentation/dashboard_providers.dart';
import 'package:control_de_gastos/features/transacciones/domain/transaccion.dart';
import 'package:flutter_test/flutter_test.dart';

Transaccion _tx({
  required String tipo,
  required double montoBs,
  String? categoria,
  double? comisionBs,
  int dia = 3,
}) {
  return Transaccion(
    id: 't$montoBs$tipo$dia',
    fecha: DateTime(2026, 7, dia),
    tipo: tipo,
    montoBs: montoBs,
    categoria: categoria,
    comisionBs: comisionBs,
  );
}

void main() {
  test('calcularResumen agrupa por categoría y calcula balance', () {
    final catalogo = <String, Categoria>{
      'Comida': const Categoria(
        id: '1',
        nombre: 'Comida',
        colorHex: 0xFFEA9C8D,
        orden: 0,
      ),
    };

    final tx = [
      _tx(tipo: 'entrada', montoBs: 100),
      _tx(tipo: 'salida', montoBs: 30, categoria: 'Comida'),
      _tx(tipo: 'salida', montoBs: 20), // sin categoría
      _tx(tipo: 'rechazado', montoBs: 0), // no cuenta
      _tx(
        tipo: 'salida',
        montoBs: 10,
        categoria: 'NoExiste',
      ), // orfana → Sin categoría
    ];

    final r = calcularResumen(tx, MonedaApp.bs, catalogo);

    expect(r.entradas, 100);
    expect(r.salidas, 60); // 30 + 20 + 10
    expect(r.balance, 40);
    // Ordenado desc: Sin categoría (30) antes que Comida (30)? empatan; verificamos montos.
    final comida = r.categorias.firstWhere((c) => c.nombre == 'Comida');
    final sinCat = r.categorias.firstWhere((c) => c.nombre == 'Sin categoría');
    expect(comida.monto, 30);
    expect(sinCat.monto, 30); // 20 + 10 (la orfana cae aquí)
    expect(comida.colorHex, 0xFFEA9C8D);
    expect(sinCat.colorHex, colorSinCategoria);
  });

  test('las categorías "no contar" se excluyen de todos los cálculos', () {
    final catalogo = <String, Categoria>{
      'Comida': const Categoria(
        id: '1',
        nombre: 'Comida',
        colorHex: 0xFFEA9C8D,
        orden: 0,
      ),
      'Papá': const Categoria(
        id: '2',
        nombre: 'Papá',
        colorHex: 0xFF6EC9D8,
        orden: 1,
        contarEnEstadisticas: false,
      ),
    };

    final tx = [
      _tx(tipo: 'entrada', montoBs: 500, categoria: 'Papá'), // no cuenta
      _tx(tipo: 'entrada', montoBs: 100), // sin categoría → cuenta
      _tx(tipo: 'salida', montoBs: 30, categoria: 'Comida'),
      _tx(tipo: 'salida', montoBs: 200, categoria: 'Papá'), // no cuenta
    ];

    final r = calcularResumen(tx, MonedaApp.bs, catalogo);

    expect(r.entradas, 100); // los 500 de Papá quedan fuera
    expect(r.salidas, 30); // los 200 de Papá quedan fuera
    expect(r.balance, 70);
    expect(r.categorias.map((c) => c.nombre), isNot(contains('Papá')));
    expect(r.categorias.map((c) => c.nombre), contains('Comida'));
  });

  test('el ahorro cuenta en salidas/donut pero no en gastoReal ni balance', () {
    final catalogo = <String, Categoria>{
      'Comida': const Categoria(
        id: '1',
        nombre: 'Comida',
        colorHex: 0xFFEA9C8D,
        orden: 0,
      ),
      'Ahorro': const Categoria(
        id: '2',
        nombre: 'Ahorro',
        colorHex: 0xFF8ED4B0,
        orden: 1,
      ),
    };

    final tx = [
      _tx(tipo: 'entrada', montoBs: 100),
      _tx(tipo: 'salida', montoBs: 30, categoria: 'Comida'),
      _tx(tipo: 'salida', montoBs: 25, categoria: 'Ahorro'),
    ];

    final r = calcularResumen(
      tx,
      MonedaApp.bs,
      catalogo,
      categoriaAhorro: 'Ahorro',
    );

    expect(r.entradas, 100);
    expect(r.salidas, 55); // 30 + 25 (incluye ahorro, para el donut)
    expect(r.ahorro, 25);
    expect(r.gastoReal, 30); // 55 - 25 (sin ahorro)
    expect(r.balance, 70); // 100 - 30 (el ahorro no se resta del balance)
    // El ahorro sigue apareciendo como porción del donut/ranking.
    expect(r.categorias.map((c) => c.nombre), contains('Ahorro'));
    // No aparece en las barras semanales (solo gasto real: 30 en la semana 1).
    expect(r.semanas.first.monto, 30);
  });

  test('calcularDisponible resta montos y comisiones (incluye rechazados)', () {
    final desde = DateTime(2026, 7, 1);
    final tx = [
      // Anterior a `desde`: se ignora aunque tenga comisión.
      _tx(tipo: 'salida', montoBs: 999, comisionBs: 50, dia: 1),
      _tx(tipo: 'entrada', montoBs: 1000, dia: 5),
      _tx(tipo: 'salida', montoBs: 200, comisionBs: 5, dia: 6),
      // Rechazado: el monto NO sale, pero la comisión de Bs. 2 sí.
      _tx(tipo: 'rechazado', montoBs: 0, comisionBs: 2, dia: 7),
    ];

    final total = calcularDisponible(10000, desde, tx, const {});

    // 10000 + 1000 - 200 - 5 (comisión salida) - 2 (comisión rechazado) = 10793
    expect(total, 10793);
  });

  test('calcularDisponible ignora por completo las categorías "no contar"', () {
    final desde = DateTime(2026, 7, 1);
    final tx = [
      _tx(tipo: 'entrada', montoBs: 1000000, categoria: 'Papá', dia: 5),
      _tx(
        tipo: 'salida',
        montoBs: 600000,
        comisionBs: 1800,
        categoria: 'Papá',
        dia: 6,
      ),
      _tx(tipo: 'salida', montoBs: 200, comisionBs: 5, dia: 6),
    ];

    final total = calcularDisponible(10000, desde, tx, const {'Papá'});

    // Solo cuenta la salida normal: 10000 - 200 - 5 = 9795.
    // Ni el monto ni la comisión de Papá afectan.
    expect(total, 9795);
  });
}
