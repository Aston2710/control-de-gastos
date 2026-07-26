/// Errores tipados de la capa de red.
///
/// Toda pantalla debe distinguir estos casos (regla de CLAUDE.md):
/// sin conexión / no autorizado / servidor caído / respuesta vacía.
sealed class ApiException implements Exception {
  const ApiException(this.mensaje);

  final String mensaje;

  @override
  String toString() => 'ApiException: $mensaje';
}

class SinConexion extends ApiException {
  const SinConexion([
    super.mensaje = 'Sin conexión. Revisa tu internet e inténtalo de nuevo.',
  ]);
}

class NoAutorizado extends ApiException {
  const NoAutorizado([
    super.mensaje = 'Tu clave de acceso no es válida o expiró.',
  ]);
}

class ServidorCaido extends ApiException {
  const ServidorCaido([
    super.mensaje = 'El servidor no está disponible en este momento.',
  ]);
}

class RespuestaVacia extends ApiException {
  const RespuestaVacia([super.mensaje = 'No hay datos para mostrar.']);
}

class ErrorDesconocido extends ApiException {
  const ErrorDesconocido([super.mensaje = 'Ocurrió un error inesperado.']);
}
