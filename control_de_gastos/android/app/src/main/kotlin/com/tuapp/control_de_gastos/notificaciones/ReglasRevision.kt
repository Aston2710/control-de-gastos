package com.tuapp.control_de_gastos.notificaciones

import org.json.JSONObject
import java.text.DecimalFormat
import java.text.DecimalFormatSymbols
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/** Fila mínima de `transacciones` que necesita el worker de avisos. */
data class Movimiento(
    val id: String,
    val fecha: Date?,
    val tipo: String,
    val subtipo: String?,
    val montoBs: Double,
    val categoria: String?,
    val etiquetas: List<String>,
    val creadoEn: String,
)

/**
 * Mismas reglas que `lib/features/transacciones/domain/revision.dart`:
 * si se cambia una, cambiar la otra.
 */
object ReglasRevision {

    fun necesitaRevision(m: Movimiento): Boolean {
        val cat = m.categoria?.trim()
        val tieneCategoria = !cat.isNullOrEmpty() && cat != "Sin categoría"
        val manual = m.subtipo == null || "manual" in m.etiquetas
        return !tieneCategoria && m.tipo != "rechazado" && !manual
    }

    fun metodo(subtipo: String?): String = when (subtipo) {
        "recibido", "enviado" -> "Pago móvil"
        "transferencia" -> "Transferencia"
        "tarjeta" -> "Tarjeta"
        "pago_inmediato" -> "Pago inmediato"
        "servicio" -> "Pago de servicio"
        else -> "Movimiento"
    }

    /** `Bs. 1.234,56` (formato es-VE, igual que la app). */
    fun formatearBs(valor: Double): String {
        val simbolos = DecimalFormatSymbols(Locale.ROOT).apply {
            groupingSeparator = '.'
            decimalSeparator = ','
        }
        return "Bs. " + DecimalFormat("#,##0.00", simbolos).format(valor)
    }

    /** Hora local del teléfono, `19:51`. */
    fun hora(fecha: Date?): String? =
        fecha?.let { SimpleDateFormat("HH:mm", Locale.ROOT).format(it) }

    /** Parsea el timestamptz de PostgREST (`2026-10-30T00:00:06.72+00:00`). */
    fun parsearFecha(iso: String?): Date? {
        if (iso.isNullOrBlank()) return null
        var s = iso.trim().replace(' ', 'T').replace(Regex("\\.\\d+"), "")
        if (s.endsWith("Z")) s = s.dropLast(1) + "+00:00"
        // Postgres puede devolver el offset corto (`+00`).
        if (Regex("[+-]\\d{2}$").containsMatchIn(s)) s += ":00"
        return try {
            SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ssXXX", Locale.ROOT).parse(s)
        } catch (e: Exception) {
            null
        }
    }

    /** Milisegundos → ISO en UTC, para filtrar por `creado_en` en PostgREST. */
    fun isoUtc(ms: Long): String =
        SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'+00:00'", Locale.ROOT)
            .apply { timeZone = TimeZone.getTimeZone("UTC") }
            .format(Date(ms))

    fun desdeJson(o: JSONObject): Movimiento {
        val etiquetas = mutableListOf<String>()
        o.optJSONArray("etiquetas")?.let { arr ->
            for (i in 0 until arr.length()) etiquetas.add(arr.optString(i))
        }
        val monto = when (val v = o.opt("monto_bs")) {
            is Number -> v.toDouble()
            is String -> v.toDoubleOrNull() ?: 0.0
            else -> 0.0
        }
        return Movimiento(
            id = o.getString("id"),
            fecha = parsearFecha(o.texto("fecha")),
            tipo = o.texto("tipo") ?: "",
            subtipo = o.texto("subtipo"),
            montoBs = monto,
            categoria = o.texto("categoria"),
            etiquetas = etiquetas,
            creadoEn = o.texto("creado_en") ?: "",
        )
    }

    // org.json devuelve "null" (texto) con optString en campos nulos.
    private fun JSONObject.texto(clave: String): String? =
        if (isNull(clave)) null else optString(clave)
}
