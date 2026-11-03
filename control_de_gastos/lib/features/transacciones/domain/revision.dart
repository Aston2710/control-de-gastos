import 'transaccion.dart';

// Bandeja "Por revisar": qué movimientos entran y qué categoría sugerir.
// Funciones puras, sin dependencias de Flutter, para poder testearlas.

/// `true` si el movimiento debe aparecer en la bandeja: llegó del banco
/// después de [desde], no tiene categoría y no fue rechazado. Los manuales
/// (p. ej. la nómina) quedan fuera porque ya se registran a mano.
bool necesitaRevision(Transaccion t, DateTime desde) {
  if (t.tieneCategoria || t.esRechazado || esManual(t)) return false;
  final llegada = t.creadoEn ?? t.fecha;
  return !llegada.isBefore(desde);
}

/// Movimientos registrados a mano desde la app (no vienen de un correo).
bool esManual(Transaccion t) =>
    t.subtipo == null || t.etiquetas.contains('manual');

/// Pendientes de revisión, el más reciente primero.
List<Transaccion> pendientesDeRevision(
  List<Transaccion> todas,
  DateTime desde,
) {
  final lista = todas.where((t) => necesitaRevision(t, desde)).toList()
    ..sort((a, b) => b.fecha.compareTo(a.fecha));
  return lista;
}

/// Una categoría sugerida y cuántas veces se usó con el mismo destino.
class Sugerencia {
  const Sugerencia(this.categoria, this.veces);

  final String categoria;
  final int veces;
}

/// Resultado de buscar en el historial pagos al mismo destino.
class Sugerencias {
  const Sugerencias({
    this.items = const <Sugerencia>[],
    this.porTerminacion = false,
    this.terminacionCompartida = false,
  });

  /// Categorías ordenadas de la más usada a la menos usada.
  final List<Sugerencia> items;

  /// `true` si el destino viene enmascarado (`****89`) y se comparó solo por
  /// los dos últimos dígitos.
  final bool porTerminacion;

  /// `true` si en el historial hay más de un número completo con esa misma
  /// terminación: la sugerencia puede ser de otra persona.
  final bool terminacionCompartida;

  bool get isEmpty => items.isEmpty;
}

String _digitos(String s) => s.replaceAll(RegExp(r'\D'), '');

String? _limpio(String? s) {
  final v = s?.trim();
  return (v == null || v.isEmpty) ? null : v;
}

/// Sugiere categorías para [t] según cómo se categorizaron otros movimientos
/// al mismo destino. El criterio depende del dato disponible:
/// - comercio (tarjeta) o beneficiario: coincidencia exacta del nombre;
/// - número completo (destino u origen): coincidencia exacta de dígitos;
/// - número enmascarado (`****-*****89`): coincidencia por los 2 últimos
///   dígitos, marcando si esa terminación la comparten varios números.
Sugerencias sugerenciasCategoria(
  Transaccion t,
  List<Transaccion> historial, {
  int maximo = 3,
}) {
  final otros = historial.where((o) => o.id != t.id && o.tieneCategoria);

  Iterable<Transaccion> coincidencias = const [];
  var porTerminacion = false;
  var compartida = false;

  final comercio = _limpio(t.comercio)?.toLowerCase();
  final contacto = _limpio(t.contactoDestino);
  final origen = _limpio(t.celularOrigen);
  final beneficiario = _limpio(t.beneficiario)?.toLowerCase();

  if (comercio != null) {
    coincidencias = otros.where(
      (o) => _limpio(o.comercio)?.toLowerCase() == comercio,
    );
  } else if (contacto != null && _digitos(contacto).length >= 2) {
    final digitos = _digitos(contacto);
    if (contacto.contains('*')) {
      porTerminacion = true;
      final fin = digitos.substring(digitos.length - 2);
      coincidencias = otros.where((o) {
        final d = _digitos(o.contactoDestino ?? '');
        return d.length >= 2 && d.endsWith(fin);
      });
      final completos = historial
          .map((o) => _limpio(o.contactoDestino))
          .whereType<String>()
          .where((c) => !c.contains('*'))
          .map(_digitos)
          .where((d) => d.length >= 10 && d.endsWith(fin))
          .toSet();
      compartida = completos.length > 1;
    } else {
      coincidencias = otros.where(
        (o) => _digitos(o.contactoDestino ?? '') == digitos,
      );
    }
  } else if (origen != null && _digitos(origen).isNotEmpty) {
    final digitos = _digitos(origen);
    coincidencias = otros.where(
      (o) => _digitos(o.celularOrigen ?? '') == digitos,
    );
  } else if (beneficiario != null) {
    coincidencias = otros.where(
      (o) => _limpio(o.beneficiario)?.toLowerCase() == beneficiario,
    );
  }

  final conteo = <String, int>{};
  for (final o in coincidencias) {
    final cat = o.categoria!.trim();
    conteo[cat] = (conteo[cat] ?? 0) + 1;
  }
  final items = conteo.entries.map((e) => Sugerencia(e.key, e.value)).toList()
    ..sort((a, b) => b.veces.compareTo(a.veces));

  return Sugerencias(
    items: items.take(maximo).toList(),
    porTerminacion: porTerminacion,
    terminacionCompartida: compartida,
  );
}
