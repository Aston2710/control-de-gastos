// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'configuracion.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Configuracion {

 String get id;@JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable) double? get limiteMensualBs;@JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable) double? get limiteMensualUsd;@JsonKey(name: 'alerta_porcentaje') int get alertaPorcentaje;@JsonKey(name: 'moneda_principal') String? get monedaPrincipal;@JsonKey(name: 'saldo_base', fromJson: toDoubleNullable) double? get saldoBase;@JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable) DateTime? get saldoFecha;@JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable) double? get metaAhorro;@JsonKey(name: 'meta_ahorro_moneda') String? get metaAhorroMoneda;@JsonKey(name: 'meta_ahorro_categoria') String? get metaAhorroCategoria;// Ancla del ahorro total: euros que ya existían antes de `ahorroFecha`.
// Mismo patrón que saldoBase/saldoFecha, pero para la "segunda cuenta".
@JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable) double? get ahorroBaseEur;@JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable) DateTime? get ahorroFecha;// Corte de la bandeja "Por revisar": solo entran movimientos desde aquí.
@JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable) DateTime? get revisionDesde;
/// Create a copy of Configuracion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConfiguracionCopyWith<Configuracion> get copyWith => _$ConfiguracionCopyWithImpl<Configuracion>(this as Configuracion, _$identity);

  /// Serializes this Configuracion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Configuracion&&(identical(other.id, id) || other.id == id)&&(identical(other.limiteMensualBs, limiteMensualBs) || other.limiteMensualBs == limiteMensualBs)&&(identical(other.limiteMensualUsd, limiteMensualUsd) || other.limiteMensualUsd == limiteMensualUsd)&&(identical(other.alertaPorcentaje, alertaPorcentaje) || other.alertaPorcentaje == alertaPorcentaje)&&(identical(other.monedaPrincipal, monedaPrincipal) || other.monedaPrincipal == monedaPrincipal)&&(identical(other.saldoBase, saldoBase) || other.saldoBase == saldoBase)&&(identical(other.saldoFecha, saldoFecha) || other.saldoFecha == saldoFecha)&&(identical(other.metaAhorro, metaAhorro) || other.metaAhorro == metaAhorro)&&(identical(other.metaAhorroMoneda, metaAhorroMoneda) || other.metaAhorroMoneda == metaAhorroMoneda)&&(identical(other.metaAhorroCategoria, metaAhorroCategoria) || other.metaAhorroCategoria == metaAhorroCategoria)&&(identical(other.ahorroBaseEur, ahorroBaseEur) || other.ahorroBaseEur == ahorroBaseEur)&&(identical(other.ahorroFecha, ahorroFecha) || other.ahorroFecha == ahorroFecha)&&(identical(other.revisionDesde, revisionDesde) || other.revisionDesde == revisionDesde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,limiteMensualBs,limiteMensualUsd,alertaPorcentaje,monedaPrincipal,saldoBase,saldoFecha,metaAhorro,metaAhorroMoneda,metaAhorroCategoria,ahorroBaseEur,ahorroFecha,revisionDesde);

@override
String toString() {
  return 'Configuracion(id: $id, limiteMensualBs: $limiteMensualBs, limiteMensualUsd: $limiteMensualUsd, alertaPorcentaje: $alertaPorcentaje, monedaPrincipal: $monedaPrincipal, saldoBase: $saldoBase, saldoFecha: $saldoFecha, metaAhorro: $metaAhorro, metaAhorroMoneda: $metaAhorroMoneda, metaAhorroCategoria: $metaAhorroCategoria, ahorroBaseEur: $ahorroBaseEur, ahorroFecha: $ahorroFecha, revisionDesde: $revisionDesde)';
}


}

/// @nodoc
abstract mixin class $ConfiguracionCopyWith<$Res>  {
  factory $ConfiguracionCopyWith(Configuracion value, $Res Function(Configuracion) _then) = _$ConfiguracionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable) double? limiteMensualBs,@JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable) double? limiteMensualUsd,@JsonKey(name: 'alerta_porcentaje') int alertaPorcentaje,@JsonKey(name: 'moneda_principal') String? monedaPrincipal,@JsonKey(name: 'saldo_base', fromJson: toDoubleNullable) double? saldoBase,@JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable) DateTime? saldoFecha,@JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable) double? metaAhorro,@JsonKey(name: 'meta_ahorro_moneda') String? metaAhorroMoneda,@JsonKey(name: 'meta_ahorro_categoria') String? metaAhorroCategoria,@JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable) double? ahorroBaseEur,@JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable) DateTime? ahorroFecha,@JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable) DateTime? revisionDesde
});




}
/// @nodoc
class _$ConfiguracionCopyWithImpl<$Res>
    implements $ConfiguracionCopyWith<$Res> {
  _$ConfiguracionCopyWithImpl(this._self, this._then);

  final Configuracion _self;
  final $Res Function(Configuracion) _then;

/// Create a copy of Configuracion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? limiteMensualBs = freezed,Object? limiteMensualUsd = freezed,Object? alertaPorcentaje = null,Object? monedaPrincipal = freezed,Object? saldoBase = freezed,Object? saldoFecha = freezed,Object? metaAhorro = freezed,Object? metaAhorroMoneda = freezed,Object? metaAhorroCategoria = freezed,Object? ahorroBaseEur = freezed,Object? ahorroFecha = freezed,Object? revisionDesde = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,limiteMensualBs: freezed == limiteMensualBs ? _self.limiteMensualBs : limiteMensualBs // ignore: cast_nullable_to_non_nullable
as double?,limiteMensualUsd: freezed == limiteMensualUsd ? _self.limiteMensualUsd : limiteMensualUsd // ignore: cast_nullable_to_non_nullable
as double?,alertaPorcentaje: null == alertaPorcentaje ? _self.alertaPorcentaje : alertaPorcentaje // ignore: cast_nullable_to_non_nullable
as int,monedaPrincipal: freezed == monedaPrincipal ? _self.monedaPrincipal : monedaPrincipal // ignore: cast_nullable_to_non_nullable
as String?,saldoBase: freezed == saldoBase ? _self.saldoBase : saldoBase // ignore: cast_nullable_to_non_nullable
as double?,saldoFecha: freezed == saldoFecha ? _self.saldoFecha : saldoFecha // ignore: cast_nullable_to_non_nullable
as DateTime?,metaAhorro: freezed == metaAhorro ? _self.metaAhorro : metaAhorro // ignore: cast_nullable_to_non_nullable
as double?,metaAhorroMoneda: freezed == metaAhorroMoneda ? _self.metaAhorroMoneda : metaAhorroMoneda // ignore: cast_nullable_to_non_nullable
as String?,metaAhorroCategoria: freezed == metaAhorroCategoria ? _self.metaAhorroCategoria : metaAhorroCategoria // ignore: cast_nullable_to_non_nullable
as String?,ahorroBaseEur: freezed == ahorroBaseEur ? _self.ahorroBaseEur : ahorroBaseEur // ignore: cast_nullable_to_non_nullable
as double?,ahorroFecha: freezed == ahorroFecha ? _self.ahorroFecha : ahorroFecha // ignore: cast_nullable_to_non_nullable
as DateTime?,revisionDesde: freezed == revisionDesde ? _self.revisionDesde : revisionDesde // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Configuracion].
extension ConfiguracionPatterns on Configuracion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Configuracion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Configuracion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Configuracion value)  $default,){
final _that = this;
switch (_that) {
case _Configuracion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Configuracion value)?  $default,){
final _that = this;
switch (_that) {
case _Configuracion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable)  double? limiteMensualBs, @JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable)  double? limiteMensualUsd, @JsonKey(name: 'alerta_porcentaje')  int alertaPorcentaje, @JsonKey(name: 'moneda_principal')  String? monedaPrincipal, @JsonKey(name: 'saldo_base', fromJson: toDoubleNullable)  double? saldoBase, @JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable)  DateTime? saldoFecha, @JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable)  double? metaAhorro, @JsonKey(name: 'meta_ahorro_moneda')  String? metaAhorroMoneda, @JsonKey(name: 'meta_ahorro_categoria')  String? metaAhorroCategoria, @JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable)  double? ahorroBaseEur, @JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable)  DateTime? ahorroFecha, @JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable)  DateTime? revisionDesde)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Configuracion() when $default != null:
return $default(_that.id,_that.limiteMensualBs,_that.limiteMensualUsd,_that.alertaPorcentaje,_that.monedaPrincipal,_that.saldoBase,_that.saldoFecha,_that.metaAhorro,_that.metaAhorroMoneda,_that.metaAhorroCategoria,_that.ahorroBaseEur,_that.ahorroFecha,_that.revisionDesde);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable)  double? limiteMensualBs, @JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable)  double? limiteMensualUsd, @JsonKey(name: 'alerta_porcentaje')  int alertaPorcentaje, @JsonKey(name: 'moneda_principal')  String? monedaPrincipal, @JsonKey(name: 'saldo_base', fromJson: toDoubleNullable)  double? saldoBase, @JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable)  DateTime? saldoFecha, @JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable)  double? metaAhorro, @JsonKey(name: 'meta_ahorro_moneda')  String? metaAhorroMoneda, @JsonKey(name: 'meta_ahorro_categoria')  String? metaAhorroCategoria, @JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable)  double? ahorroBaseEur, @JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable)  DateTime? ahorroFecha, @JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable)  DateTime? revisionDesde)  $default,) {final _that = this;
switch (_that) {
case _Configuracion():
return $default(_that.id,_that.limiteMensualBs,_that.limiteMensualUsd,_that.alertaPorcentaje,_that.monedaPrincipal,_that.saldoBase,_that.saldoFecha,_that.metaAhorro,_that.metaAhorroMoneda,_that.metaAhorroCategoria,_that.ahorroBaseEur,_that.ahorroFecha,_that.revisionDesde);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable)  double? limiteMensualBs, @JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable)  double? limiteMensualUsd, @JsonKey(name: 'alerta_porcentaje')  int alertaPorcentaje, @JsonKey(name: 'moneda_principal')  String? monedaPrincipal, @JsonKey(name: 'saldo_base', fromJson: toDoubleNullable)  double? saldoBase, @JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable)  DateTime? saldoFecha, @JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable)  double? metaAhorro, @JsonKey(name: 'meta_ahorro_moneda')  String? metaAhorroMoneda, @JsonKey(name: 'meta_ahorro_categoria')  String? metaAhorroCategoria, @JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable)  double? ahorroBaseEur, @JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable)  DateTime? ahorroFecha, @JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable)  DateTime? revisionDesde)?  $default,) {final _that = this;
switch (_that) {
case _Configuracion() when $default != null:
return $default(_that.id,_that.limiteMensualBs,_that.limiteMensualUsd,_that.alertaPorcentaje,_that.monedaPrincipal,_that.saldoBase,_that.saldoFecha,_that.metaAhorro,_that.metaAhorroMoneda,_that.metaAhorroCategoria,_that.ahorroBaseEur,_that.ahorroFecha,_that.revisionDesde);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Configuracion extends Configuracion {
  const _Configuracion({required this.id, @JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable) this.limiteMensualBs, @JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable) this.limiteMensualUsd, @JsonKey(name: 'alerta_porcentaje') this.alertaPorcentaje = 80, @JsonKey(name: 'moneda_principal') this.monedaPrincipal, @JsonKey(name: 'saldo_base', fromJson: toDoubleNullable) this.saldoBase, @JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable) this.saldoFecha, @JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable) this.metaAhorro, @JsonKey(name: 'meta_ahorro_moneda') this.metaAhorroMoneda, @JsonKey(name: 'meta_ahorro_categoria') this.metaAhorroCategoria, @JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable) this.ahorroBaseEur, @JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable) this.ahorroFecha, @JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable) this.revisionDesde}): super._();
  factory _Configuracion.fromJson(Map<String, dynamic> json) => _$ConfiguracionFromJson(json);

@override final  String id;
@override@JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable) final  double? limiteMensualBs;
@override@JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable) final  double? limiteMensualUsd;
@override@JsonKey(name: 'alerta_porcentaje') final  int alertaPorcentaje;
@override@JsonKey(name: 'moneda_principal') final  String? monedaPrincipal;
@override@JsonKey(name: 'saldo_base', fromJson: toDoubleNullable) final  double? saldoBase;
@override@JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable) final  DateTime? saldoFecha;
@override@JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable) final  double? metaAhorro;
@override@JsonKey(name: 'meta_ahorro_moneda') final  String? metaAhorroMoneda;
@override@JsonKey(name: 'meta_ahorro_categoria') final  String? metaAhorroCategoria;
// Ancla del ahorro total: euros que ya existían antes de `ahorroFecha`.
// Mismo patrón que saldoBase/saldoFecha, pero para la "segunda cuenta".
@override@JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable) final  double? ahorroBaseEur;
@override@JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable) final  DateTime? ahorroFecha;
// Corte de la bandeja "Por revisar": solo entran movimientos desde aquí.
@override@JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable) final  DateTime? revisionDesde;

/// Create a copy of Configuracion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConfiguracionCopyWith<_Configuracion> get copyWith => __$ConfiguracionCopyWithImpl<_Configuracion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConfiguracionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Configuracion&&(identical(other.id, id) || other.id == id)&&(identical(other.limiteMensualBs, limiteMensualBs) || other.limiteMensualBs == limiteMensualBs)&&(identical(other.limiteMensualUsd, limiteMensualUsd) || other.limiteMensualUsd == limiteMensualUsd)&&(identical(other.alertaPorcentaje, alertaPorcentaje) || other.alertaPorcentaje == alertaPorcentaje)&&(identical(other.monedaPrincipal, monedaPrincipal) || other.monedaPrincipal == monedaPrincipal)&&(identical(other.saldoBase, saldoBase) || other.saldoBase == saldoBase)&&(identical(other.saldoFecha, saldoFecha) || other.saldoFecha == saldoFecha)&&(identical(other.metaAhorro, metaAhorro) || other.metaAhorro == metaAhorro)&&(identical(other.metaAhorroMoneda, metaAhorroMoneda) || other.metaAhorroMoneda == metaAhorroMoneda)&&(identical(other.metaAhorroCategoria, metaAhorroCategoria) || other.metaAhorroCategoria == metaAhorroCategoria)&&(identical(other.ahorroBaseEur, ahorroBaseEur) || other.ahorroBaseEur == ahorroBaseEur)&&(identical(other.ahorroFecha, ahorroFecha) || other.ahorroFecha == ahorroFecha)&&(identical(other.revisionDesde, revisionDesde) || other.revisionDesde == revisionDesde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,limiteMensualBs,limiteMensualUsd,alertaPorcentaje,monedaPrincipal,saldoBase,saldoFecha,metaAhorro,metaAhorroMoneda,metaAhorroCategoria,ahorroBaseEur,ahorroFecha,revisionDesde);

@override
String toString() {
  return 'Configuracion(id: $id, limiteMensualBs: $limiteMensualBs, limiteMensualUsd: $limiteMensualUsd, alertaPorcentaje: $alertaPorcentaje, monedaPrincipal: $monedaPrincipal, saldoBase: $saldoBase, saldoFecha: $saldoFecha, metaAhorro: $metaAhorro, metaAhorroMoneda: $metaAhorroMoneda, metaAhorroCategoria: $metaAhorroCategoria, ahorroBaseEur: $ahorroBaseEur, ahorroFecha: $ahorroFecha, revisionDesde: $revisionDesde)';
}


}

/// @nodoc
abstract mixin class _$ConfiguracionCopyWith<$Res> implements $ConfiguracionCopyWith<$Res> {
  factory _$ConfiguracionCopyWith(_Configuracion value, $Res Function(_Configuracion) _then) = __$ConfiguracionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'limite_mensual_bs', fromJson: toDoubleNullable) double? limiteMensualBs,@JsonKey(name: 'limite_mensual_usd', fromJson: toDoubleNullable) double? limiteMensualUsd,@JsonKey(name: 'alerta_porcentaje') int alertaPorcentaje,@JsonKey(name: 'moneda_principal') String? monedaPrincipal,@JsonKey(name: 'saldo_base', fromJson: toDoubleNullable) double? saldoBase,@JsonKey(name: 'saldo_fecha', fromJson: toFechaLocalNullable) DateTime? saldoFecha,@JsonKey(name: 'meta_ahorro', fromJson: toDoubleNullable) double? metaAhorro,@JsonKey(name: 'meta_ahorro_moneda') String? metaAhorroMoneda,@JsonKey(name: 'meta_ahorro_categoria') String? metaAhorroCategoria,@JsonKey(name: 'ahorro_base_eur', fromJson: toDoubleNullable) double? ahorroBaseEur,@JsonKey(name: 'ahorro_fecha', fromJson: toFechaLocalNullable) DateTime? ahorroFecha,@JsonKey(name: 'revision_desde', fromJson: toFechaLocalNullable) DateTime? revisionDesde
});




}
/// @nodoc
class __$ConfiguracionCopyWithImpl<$Res>
    implements _$ConfiguracionCopyWith<$Res> {
  __$ConfiguracionCopyWithImpl(this._self, this._then);

  final _Configuracion _self;
  final $Res Function(_Configuracion) _then;

/// Create a copy of Configuracion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? limiteMensualBs = freezed,Object? limiteMensualUsd = freezed,Object? alertaPorcentaje = null,Object? monedaPrincipal = freezed,Object? saldoBase = freezed,Object? saldoFecha = freezed,Object? metaAhorro = freezed,Object? metaAhorroMoneda = freezed,Object? metaAhorroCategoria = freezed,Object? ahorroBaseEur = freezed,Object? ahorroFecha = freezed,Object? revisionDesde = freezed,}) {
  return _then(_Configuracion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,limiteMensualBs: freezed == limiteMensualBs ? _self.limiteMensualBs : limiteMensualBs // ignore: cast_nullable_to_non_nullable
as double?,limiteMensualUsd: freezed == limiteMensualUsd ? _self.limiteMensualUsd : limiteMensualUsd // ignore: cast_nullable_to_non_nullable
as double?,alertaPorcentaje: null == alertaPorcentaje ? _self.alertaPorcentaje : alertaPorcentaje // ignore: cast_nullable_to_non_nullable
as int,monedaPrincipal: freezed == monedaPrincipal ? _self.monedaPrincipal : monedaPrincipal // ignore: cast_nullable_to_non_nullable
as String?,saldoBase: freezed == saldoBase ? _self.saldoBase : saldoBase // ignore: cast_nullable_to_non_nullable
as double?,saldoFecha: freezed == saldoFecha ? _self.saldoFecha : saldoFecha // ignore: cast_nullable_to_non_nullable
as DateTime?,metaAhorro: freezed == metaAhorro ? _self.metaAhorro : metaAhorro // ignore: cast_nullable_to_non_nullable
as double?,metaAhorroMoneda: freezed == metaAhorroMoneda ? _self.metaAhorroMoneda : metaAhorroMoneda // ignore: cast_nullable_to_non_nullable
as String?,metaAhorroCategoria: freezed == metaAhorroCategoria ? _self.metaAhorroCategoria : metaAhorroCategoria // ignore: cast_nullable_to_non_nullable
as String?,ahorroBaseEur: freezed == ahorroBaseEur ? _self.ahorroBaseEur : ahorroBaseEur // ignore: cast_nullable_to_non_nullable
as double?,ahorroFecha: freezed == ahorroFecha ? _self.ahorroFecha : ahorroFecha // ignore: cast_nullable_to_non_nullable
as DateTime?,revisionDesde: freezed == revisionDesde ? _self.revisionDesde : revisionDesde // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
