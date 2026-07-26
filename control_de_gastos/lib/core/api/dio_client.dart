import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_config.dart';
import 'api_exception.dart';

/// Provider del cliente HTTP base.
///
/// El interceptor de autenticación (Bearer token) y el manejo de 401 se añaden
/// en la Fase 1 (auth).
final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: const {'Content-Type': 'application/json'},
    ),
  );
});

/// Traduce cualquier error de red al [ApiException] correspondiente.
ApiException mapearError(Object error) {
  if (error is ApiException) return error;
  if (error is! DioException) return const ErrorDesconocido();

  switch (error.type) {
    case DioExceptionType.connectionError:
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const SinConexion();
    case DioExceptionType.badResponse:
      final codigo = error.response?.statusCode ?? 0;
      if (codigo == 401 || codigo == 403) return const NoAutorizado();
      if (codigo >= 500) return const ServidorCaido();
      if (codigo == 404) return const RespuestaVacia();
      return const ErrorDesconocido();
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.unknown:
      return const ErrorDesconocido();
  }
}
