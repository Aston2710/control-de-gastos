import 'package:freezed_annotation/freezed_annotation.dart';

part 'categoria.freezed.dart';
part 'categoria.g.dart';

/// Categoría definida por el usuario. Vive SOLO en el dispositivo
/// (`shared_preferences`); en Supabase solo se guarda su `nombre` dentro del
/// campo `categoria` de cada transacción.
@freezed
abstract class Categoria with _$Categoria {
  const factory Categoria({
    required String id,
    required String nombre,
    required int colorHex,
    required int orden,
    // Si es `false`, las transacciones de esta categoría no se cuentan en
    // ningún cálculo (donut, gastos, entradas, dinero disponible); solo quedan
    // como registro en Movimientos. Útil, p. ej., para dinero de terceros que
    // solo pasa por la cuenta. Por defecto todas cuentan.
    @Default(true) bool contarEnEstadisticas,
  }) = _Categoria;

  factory Categoria.fromJson(Map<String, dynamic> json) =>
      _$CategoriaFromJson(json);
}

/// Paleta curada para elegir color de categoría (coherente con el prototipo).
const List<int> paletaCategorias = [
  0xFFEA9C8D, // salmón
  0xFF6EC9D8, // turquesa
  0xFF9EB8C4, // azul grisáceo
  0xFFB7A6E3, // lila
  0xFFE3C98E, // ámbar
  0xFF8ED4B0, // verde menta
  0xFF7FD6A4, // verde
  0xFFE39A9A, // rojo suave
  0xFF9CC4E3, // celeste
  0xFFD8B36E, // mostaza
  0xFFA6E3C1, // aguamarina
  0xFFC9A6E3, // violeta
];
