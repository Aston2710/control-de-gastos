/// Configuración de red.
///
/// NOTA (§10.1 del master-plan): la URL base puede variar entre la API de
/// Railway y un backend local. Está pendiente confirmar con el usuario cuál usar.
/// No hardcodear credenciales aquí; la API_KEY se inyecta en tiempo de ejecución.
abstract final class ApiConfig {
  static const String baseUrl = 'https://worker-production-360b.up.railway.app';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
