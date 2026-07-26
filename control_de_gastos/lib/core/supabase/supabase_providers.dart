import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../api/api_exception.dart';

/// Cliente de Supabase ya inicializado (ver `main()`).
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

/// Traduce errores de Supabase / red al [ApiException] correspondiente.
ApiException mapearErrorSupabase(Object error) {
  if (error is ApiException) return error;
  if (error is SocketException || error is TimeoutException) {
    return const SinConexion();
  }
  if (error is PostgrestException) {
    final codigo = error.code;
    if (codigo == '401' || codigo == '403' || codigo == 'PGRST301') {
      return const NoAutorizado();
    }
    return ServidorCaido(error.message);
  }
  if (error is AuthException) return const NoAutorizado();

  final msg = error.toString().toLowerCase();
  if (msg.contains('socketexception') ||
      msg.contains('failed host lookup') ||
      msg.contains('connection')) {
    return const SinConexion();
  }
  return const ErrorDesconocido();
}
