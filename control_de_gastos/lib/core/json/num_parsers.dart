// Helpers de parseo tolerante para valores que Supabase/PostgREST puede devolver
// como número o como String (típico en columnas `numeric`).

double toDoubleNonNull(Object? v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

double? toDoubleNullable(Object? v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

List<String> toStringList(Object? v) {
  if (v == null) return const [];
  if (v is List) return v.map((e) => e.toString()).toList();
  return const [];
}

// ── Fechas ────────────────────────────────────────────────────────────────
// Supabase guarda `timestamptz` en UTC. Dart parsea "…+00:00" como DateTime
// UTC, y `.hour`/`.day` de un DateTime UTC dan la hora de Greenwich (4 horas
// adelantada en Venezuela). Por eso toda fecha leída pasa a hora local aquí.

DateTime toFechaLocal(Object? v) => DateTime.parse(v as String).toLocal();

DateTime? toFechaLocalNullable(Object? v) =>
    v == null ? null : DateTime.parse(v as String).toLocal();

/// Fecha para enviar a Supabase. Un DateTime local sin `.toUtc()` se envía sin
/// zona horaria y Postgres lo toma como UTC: queda corrido 4 horas.
String fechaParaSupabase(DateTime fecha) => fecha.toUtc().toIso8601String();
