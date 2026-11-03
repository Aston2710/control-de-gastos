package com.tuapp.control_de_gastos.notificaciones

import android.content.Context
import android.os.Build
import android.util.Log
import androidx.work.Constraints
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.OutOfQuotaPolicy
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import org.json.JSONArray
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/** Datos que el worker necesita guardados en el teléfono (los pone la app). */
class PrefsNotificaciones(ctx: Context) {
    private val p = ctx.getSharedPreferences("banktrack_notificaciones", Context.MODE_PRIVATE)

    var url: String?
        get() = p.getString("url", null)
        set(v) = p.edit().putString("url", v).apply()
    var clave: String?
        get() = p.getString("clave", null)
        set(v) = p.edit().putString("clave", v).apply()

    /** Corte de la bandeja en ms (mismo valor que `revision_desde` en Flutter). */
    var revisionDesde: Long
        get() = p.getLong("revision_desde", 0L)
        set(v) = p.edit().putLong("revision_desde", v).apply()

    /** `creado_en` del último movimiento ya revisado por el worker. */
    var ultimoCreado: String?
        get() = p.getString("ultimo_creado", null)
        set(v) = p.edit().putString("ultimo_creado", v).apply()

    /** Día (`yyyy-MM-dd`) del último recordatorio diario enviado. */
    var ultimoRecordatorio: String?
        get() = p.getString("ultimo_recordatorio", null)
        set(v) = p.edit().putString("ultimo_recordatorio", v).apply()

    var permisoPedido: Boolean
        get() = p.getBoolean("permiso_pedido", false)
        set(v) = p.edit().putBoolean("permiso_pedido", v).apply()
}

/**
 * Lo lanza [AlarmaAvisos] cada ~15 min en segundo plano: busca en Supabase los movimientos que
 * entraron desde la última revisión, avisa los que no tienen categoría y, a
 * partir de las 9 pm, manda un recordatorio diario si quedan pendientes.
 */
class PagosWorker(ctx: Context, params: WorkerParameters) : Worker(ctx, params) {

    override fun doWork(): Result {
        val prefs = PrefsNotificaciones(applicationContext)
        val url = prefs.url
        val clave = prefs.clave
        if (url == null || clave == null || prefs.revisionDesde == 0L) {
            return Result.success() // la app aún no lo configuró
        }
        val corte = ReglasRevision.isoUtc(prefs.revisionDesde)
        return try {
            val nuevos = consultar(url, clave, prefs.ultimoCreado ?: corte)
            val porAvisar = nuevos.filter(ReglasRevision::necesitaRevision)
            porAvisar.forEach { Notificador.pago(applicationContext, it) }
            if (nuevos.isNotEmpty()) prefs.ultimoCreado = nuevos.last().creadoEn
            Log.i(TAG, "nuevos=${nuevos.size} avisados=${porAvisar.size}")

            recordatorioSiToca(prefs, url, clave, corte)
            Result.success()
        } catch (e: Exception) {
            Log.w(TAG, "no se pudo consultar Supabase: ${e.message}")
            Result.retry()
        }
    }

    private fun recordatorioSiToca(prefs: PrefsNotificaciones, url: String, clave: String, corte: String) {
        val ahora = Calendar.getInstance()
        val hoy = SimpleDateFormat("yyyy-MM-dd", Locale.ROOT).format(Date())
        if (ahora.get(Calendar.HOUR_OF_DAY) < HORA_RECORDATORIO || prefs.ultimoRecordatorio == hoy) return
        val pendientes = consultar(url, clave, corte).count(ReglasRevision::necesitaRevision)
        if (pendientes > 0) Notificador.recordatorio(applicationContext, pendientes)
        prefs.ultimoRecordatorio = hoy
        Log.i(TAG, "recordatorio pendientes=$pendientes")
    }

    /** Movimientos con `creado_en` posterior a [desdeIso], del más viejo al más nuevo. */
    private fun consultar(url: String, clave: String, desdeIso: String): List<Movimiento> {
        val consulta = "select=id,fecha,tipo,subtipo,monto_bs,categoria,etiquetas,creado_en" +
            "&creado_en=gt.${URLEncoder.encode(desdeIso, "UTF-8")}" +
            "&order=creado_en.asc&limit=500"
        val con = URL("$url/rest/v1/transacciones?$consulta").openConnection() as HttpURLConnection
        try {
            con.connectTimeout = 15_000
            con.readTimeout = 15_000
            con.setRequestProperty("apikey", clave)
            con.setRequestProperty("Accept", "application/json")
            if (con.responseCode != 200) throw IOException("HTTP ${con.responseCode}")
            val cuerpo = con.inputStream.bufferedReader().use { it.readText() }
            val arr = JSONArray(cuerpo)
            return (0 until arr.length()).map { ReglasRevision.desdeJson(arr.getJSONObject(it)) }
        } finally {
            con.disconnect()
        }
    }

    companion object {
        private const val TAG = "BankTrackAvisos"
        private const val HORA_RECORDATORIO = 21
        private const val TRABAJO_PERIODICO = "avisos-pagos"
        private const val TRABAJO_AHORA = "avisos-pagos-ahora"

        private val conRed = Constraints.Builder()
            .setRequiredNetworkType(NetworkType.CONNECTED)
            .build()

        /**
         * Programa la revisión periódica con [AlarmaAvisos]. Retira el trabajo
         * periódico de versiones anteriores para que no corran dos a la vez.
         */
        fun programar(ctx: Context) {
            WorkManager.getInstance(ctx).cancelUniqueWork(TRABAJO_PERIODICO)
            AlarmaAvisos.programar(ctx)
        }

        /** Una revisión inmediata (botón "Buscar pagos ahora" en Ajustes). */
        fun revisarAhora(ctx: Context) = encolar(ctx, ExistingWorkPolicy.REPLACE)

        /** Revisión lanzada por la alarma; si ya hay una en curso, la deja terminar. */
        fun revisarUrgente(ctx: Context) = encolar(ctx, ExistingWorkPolicy.KEEP)

        private fun encolar(ctx: Context, politica: ExistingWorkPolicy) {
            val req = OneTimeWorkRequestBuilder<PagosWorker>().setConstraints(conRed)
            // Urgente = sin las condiciones extra (cargando, etc.) que Android 15
            // añade a los trabajos normales. Antes de Android 12 exigiría un
            // servicio en primer plano, así que ahí va como trabajo normal.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                req.setExpedited(OutOfQuotaPolicy.RUN_AS_NON_EXPEDITED_WORK_REQUEST)
            }
            WorkManager.getInstance(ctx).enqueueUniqueWork(TRABAJO_AHORA, politica, req.build())
        }
    }
}
