// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bolsillo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Bolsillo {

 String get id; String get nombre; String get moneda; int get orden; bool get archivado;
/// Create a copy of Bolsillo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BolsilloCopyWith<Bolsillo> get copyWith => _$BolsilloCopyWithImpl<Bolsillo>(this as Bolsillo, _$identity);

  /// Serializes this Bolsillo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Bolsillo&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.moneda, moneda) || other.moneda == moneda)&&(identical(other.orden, orden) || other.orden == orden)&&(identical(other.archivado, archivado) || other.archivado == archivado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,moneda,orden,archivado);

@override
String toString() {
  return 'Bolsillo(id: $id, nombre: $nombre, moneda: $moneda, orden: $orden, archivado: $archivado)';
}


}

/// @nodoc
abstract mixin class $BolsilloCopyWith<$Res>  {
  factory $BolsilloCopyWith(Bolsillo value, $Res Function(Bolsillo) _then) = _$BolsilloCopyWithImpl;
@useResult
$Res call({
 String id, String nombre, String moneda, int orden, bool archivado
});




}
/// @nodoc
class _$BolsilloCopyWithImpl<$Res>
    implements $BolsilloCopyWith<$Res> {
  _$BolsilloCopyWithImpl(this._self, this._then);

  final Bolsillo _self;
  final $Res Function(Bolsillo) _then;

/// Create a copy of Bolsillo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,Object? moneda = null,Object? orden = null,Object? archivado = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,orden: null == orden ? _self.orden : orden // ignore: cast_nullable_to_non_nullable
as int,archivado: null == archivado ? _self.archivado : archivado // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Bolsillo].
extension BolsilloPatterns on Bolsillo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Bolsillo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Bolsillo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Bolsillo value)  $default,){
final _that = this;
switch (_that) {
case _Bolsillo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Bolsillo value)?  $default,){
final _that = this;
switch (_that) {
case _Bolsillo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre,  String moneda,  int orden,  bool archivado)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Bolsillo() when $default != null:
return $default(_that.id,_that.nombre,_that.moneda,_that.orden,_that.archivado);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre,  String moneda,  int orden,  bool archivado)  $default,) {final _that = this;
switch (_that) {
case _Bolsillo():
return $default(_that.id,_that.nombre,_that.moneda,_that.orden,_that.archivado);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre,  String moneda,  int orden,  bool archivado)?  $default,) {final _that = this;
switch (_that) {
case _Bolsillo() when $default != null:
return $default(_that.id,_that.nombre,_that.moneda,_that.orden,_that.archivado);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Bolsillo extends Bolsillo {
  const _Bolsillo({required this.id, required this.nombre, this.moneda = 'usdt', this.orden = 0, this.archivado = false}): super._();
  factory _Bolsillo.fromJson(Map<String, dynamic> json) => _$BolsilloFromJson(json);

@override final  String id;
@override final  String nombre;
@override@JsonKey() final  String moneda;
@override@JsonKey() final  int orden;
@override@JsonKey() final  bool archivado;

/// Create a copy of Bolsillo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BolsilloCopyWith<_Bolsillo> get copyWith => __$BolsilloCopyWithImpl<_Bolsillo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BolsilloToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Bolsillo&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.moneda, moneda) || other.moneda == moneda)&&(identical(other.orden, orden) || other.orden == orden)&&(identical(other.archivado, archivado) || other.archivado == archivado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,moneda,orden,archivado);

@override
String toString() {
  return 'Bolsillo(id: $id, nombre: $nombre, moneda: $moneda, orden: $orden, archivado: $archivado)';
}


}

/// @nodoc
abstract mixin class _$BolsilloCopyWith<$Res> implements $BolsilloCopyWith<$Res> {
  factory _$BolsilloCopyWith(_Bolsillo value, $Res Function(_Bolsillo) _then) = __$BolsilloCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre, String moneda, int orden, bool archivado
});




}
/// @nodoc
class __$BolsilloCopyWithImpl<$Res>
    implements _$BolsilloCopyWith<$Res> {
  __$BolsilloCopyWithImpl(this._self, this._then);

  final _Bolsillo _self;
  final $Res Function(_Bolsillo) _then;

/// Create a copy of Bolsillo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,Object? moneda = null,Object? orden = null,Object? archivado = null,}) {
  return _then(_Bolsillo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,orden: null == orden ? _self.orden : orden // ignore: cast_nullable_to_non_nullable
as int,archivado: null == archivado ? _self.archivado : archivado // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MovimientoAhorro {

 String get id;@JsonKey(name: 'bolsillo_id') String get bolsilloId;@JsonKey(fromJson: toFechaLocal) DateTime get fecha;@JsonKey(fromJson: toDoubleNonNull) double get monto; String? get nota;
/// Create a copy of MovimientoAhorro
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovimientoAhorroCopyWith<MovimientoAhorro> get copyWith => _$MovimientoAhorroCopyWithImpl<MovimientoAhorro>(this as MovimientoAhorro, _$identity);

  /// Serializes this MovimientoAhorro to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MovimientoAhorro&&(identical(other.id, id) || other.id == id)&&(identical(other.bolsilloId, bolsilloId) || other.bolsilloId == bolsilloId)&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.nota, nota) || other.nota == nota));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,bolsilloId,fecha,monto,nota);

@override
String toString() {
  return 'MovimientoAhorro(id: $id, bolsilloId: $bolsilloId, fecha: $fecha, monto: $monto, nota: $nota)';
}


}

/// @nodoc
abstract mixin class $MovimientoAhorroCopyWith<$Res>  {
  factory $MovimientoAhorroCopyWith(MovimientoAhorro value, $Res Function(MovimientoAhorro) _then) = _$MovimientoAhorroCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'bolsillo_id') String bolsilloId,@JsonKey(fromJson: toFechaLocal) DateTime fecha,@JsonKey(fromJson: toDoubleNonNull) double monto, String? nota
});




}
/// @nodoc
class _$MovimientoAhorroCopyWithImpl<$Res>
    implements $MovimientoAhorroCopyWith<$Res> {
  _$MovimientoAhorroCopyWithImpl(this._self, this._then);

  final MovimientoAhorro _self;
  final $Res Function(MovimientoAhorro) _then;

/// Create a copy of MovimientoAhorro
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bolsilloId = null,Object? fecha = null,Object? monto = null,Object? nota = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bolsilloId: null == bolsilloId ? _self.bolsilloId : bolsilloId // ignore: cast_nullable_to_non_nullable
as String,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as DateTime,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as double,nota: freezed == nota ? _self.nota : nota // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MovimientoAhorro].
extension MovimientoAhorroPatterns on MovimientoAhorro {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MovimientoAhorro value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MovimientoAhorro() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MovimientoAhorro value)  $default,){
final _that = this;
switch (_that) {
case _MovimientoAhorro():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MovimientoAhorro value)?  $default,){
final _that = this;
switch (_that) {
case _MovimientoAhorro() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'bolsillo_id')  String bolsilloId, @JsonKey(fromJson: toFechaLocal)  DateTime fecha, @JsonKey(fromJson: toDoubleNonNull)  double monto,  String? nota)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MovimientoAhorro() when $default != null:
return $default(_that.id,_that.bolsilloId,_that.fecha,_that.monto,_that.nota);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'bolsillo_id')  String bolsilloId, @JsonKey(fromJson: toFechaLocal)  DateTime fecha, @JsonKey(fromJson: toDoubleNonNull)  double monto,  String? nota)  $default,) {final _that = this;
switch (_that) {
case _MovimientoAhorro():
return $default(_that.id,_that.bolsilloId,_that.fecha,_that.monto,_that.nota);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'bolsillo_id')  String bolsilloId, @JsonKey(fromJson: toFechaLocal)  DateTime fecha, @JsonKey(fromJson: toDoubleNonNull)  double monto,  String? nota)?  $default,) {final _that = this;
switch (_that) {
case _MovimientoAhorro() when $default != null:
return $default(_that.id,_that.bolsilloId,_that.fecha,_that.monto,_that.nota);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MovimientoAhorro extends MovimientoAhorro {
  const _MovimientoAhorro({required this.id, @JsonKey(name: 'bolsillo_id') required this.bolsilloId, @JsonKey(fromJson: toFechaLocal) required this.fecha, @JsonKey(fromJson: toDoubleNonNull) required this.monto, this.nota}): super._();
  factory _MovimientoAhorro.fromJson(Map<String, dynamic> json) => _$MovimientoAhorroFromJson(json);

@override final  String id;
@override@JsonKey(name: 'bolsillo_id') final  String bolsilloId;
@override@JsonKey(fromJson: toFechaLocal) final  DateTime fecha;
@override@JsonKey(fromJson: toDoubleNonNull) final  double monto;
@override final  String? nota;

/// Create a copy of MovimientoAhorro
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovimientoAhorroCopyWith<_MovimientoAhorro> get copyWith => __$MovimientoAhorroCopyWithImpl<_MovimientoAhorro>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MovimientoAhorroToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MovimientoAhorro&&(identical(other.id, id) || other.id == id)&&(identical(other.bolsilloId, bolsilloId) || other.bolsilloId == bolsilloId)&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.monto, monto) || other.monto == monto)&&(identical(other.nota, nota) || other.nota == nota));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,bolsilloId,fecha,monto,nota);

@override
String toString() {
  return 'MovimientoAhorro(id: $id, bolsilloId: $bolsilloId, fecha: $fecha, monto: $monto, nota: $nota)';
}


}

/// @nodoc
abstract mixin class _$MovimientoAhorroCopyWith<$Res> implements $MovimientoAhorroCopyWith<$Res> {
  factory _$MovimientoAhorroCopyWith(_MovimientoAhorro value, $Res Function(_MovimientoAhorro) _then) = __$MovimientoAhorroCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'bolsillo_id') String bolsilloId,@JsonKey(fromJson: toFechaLocal) DateTime fecha,@JsonKey(fromJson: toDoubleNonNull) double monto, String? nota
});




}
/// @nodoc
class __$MovimientoAhorroCopyWithImpl<$Res>
    implements _$MovimientoAhorroCopyWith<$Res> {
  __$MovimientoAhorroCopyWithImpl(this._self, this._then);

  final _MovimientoAhorro _self;
  final $Res Function(_MovimientoAhorro) _then;

/// Create a copy of MovimientoAhorro
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bolsilloId = null,Object? fecha = null,Object? monto = null,Object? nota = freezed,}) {
  return _then(_MovimientoAhorro(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bolsilloId: null == bolsilloId ? _self.bolsilloId : bolsilloId // ignore: cast_nullable_to_non_nullable
as String,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as DateTime,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as double,nota: freezed == nota ? _self.nota : nota // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
