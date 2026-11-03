import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../supabase/supabase_config.dart';

/// Estado de los permisos que necesitan los avisos de pagos.
class EstadoNotificaciones {
  const EstadoNotificaciones({
    required this.notificaciones,
    required this.bateria,
    required this.inicioAutomatico,
  });

  /// Permiso de notificaciones concedido y activadas para la app.
  final bool notificaciones;

  /// La app está exenta de la optimización de batería.
  final bool bateria;

  /// Inicio automático de HyperOS/MIUI. `null`: el sistema no deja saberlo.
  final bool? inicioAutomatico;
}

/// Puente con el código Kotlin (`MainActivity` + `PagosWorker`): un worker
/// nativo revisa Supabase cada ~15 min y publica notificaciones del sistema.
/// Fuera de Android (o en tests) todas las llamadas son no-op.
abstract final class NotificacionesNativas {
  static const _canal = MethodChannel('banktrack/notificaciones');

  static bool get _disponible =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<T?> _llamar<T>(String metodo, [Object? args]) async {
    if (!_disponible) return null;
    try {
      return await _canal.invokeMethod<T>(metodo, args);
    } on PlatformException catch (e) {
      debugPrint('NotificacionesNativas.$metodo: ${e.message}');
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Le pasa al worker lo que necesita y lo programa (idempotente).
  static Future<void> activar({required DateTime desde}) =>
      _llamar<void>('activar', {
        'url': SupabaseConfig.url,
        'clave': SupabaseConfig.publishableKey,
        'desde': desde.millisecondsSinceEpoch,
      });

  static Future<EstadoNotificaciones?> estado() async {
    final m = await _llamar<Map<Object?, Object?>>('estado');
    if (m == null) return null;
    return EstadoNotificaciones(
      notificaciones: m['notificaciones'] == true,
      bateria: m['bateria'] == true,
      inicioAutomatico: m['inicioAutomatico'] as bool?,
    );
  }

  /// Diálogo del sistema la primera vez; después, los ajustes de la app.
  static Future<void> pedirPermiso() => _llamar<void>('pedirPermiso');

  /// Pide el permiso solo si nunca se pidió (para el primer arranque).
  static Future<void> pedirPermisoSiNuncaSePidio() async {
    final m = await _llamar<Map<Object?, Object?>>('estado');
    if (m == null || m['notificaciones'] == true) return;
    if (m['permisoPedido'] != true) await pedirPermiso();
  }

  static Future<void> pedirExencionBateria() =>
      _llamar<void>('pedirExencionBateria');

  static Future<void> abrirInicioAutomatico() =>
      _llamar<void>('abrirInicioAutomatico');

  static Future<void> revisarAhora() => _llamar<void>('revisarAhora');

  static Future<void> probar() => _llamar<void>('probar');

  /// Lo que pidió abrir la notificación con la que se lanzó la app (o null).
  /// Es el id de un movimiento, o `'revisar'` para la bandeja.
  static Future<String?> aperturaPendiente() => _llamar<String>('apertura');

  /// Notificaciones tocadas con la app ya abierta.
  static void escucharAperturas(void Function(String) alAbrir) {
    if (!_disponible) return;
    _canal.setMethodCallHandler((call) async {
      if (call.method == 'abrir' && call.arguments is String) {
        alAbrir(call.arguments as String);
      }
    });
  }
}
