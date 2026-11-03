package com.tuapp.control_de_gastos.notificaciones

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.tuapp.control_de_gastos.MainActivity
import com.tuapp.control_de_gastos.R

/** Publica las notificaciones nativas del sistema. */
object Notificador {
    private const val CANAL_PAGOS = "pagos"
    private const val CANAL_RECORDATORIO = "recordatorio"
    private const val ID_RECORDATORIO = 1
    private const val ID_PRUEBA = 2
    private const val COLOR_ACENTO = 0xFF6EC9D8.toInt()

    /** Extra del intent: id del movimiento a clasificar, o [ABRIR_BANDEJA]. */
    const val EXTRA_ABRIR = "banktrack_abrir"
    const val ABRIR_BANDEJA = "revisar"

    fun crearCanales(ctx: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(
            NotificationChannel(
                CANAL_PAGOS,
                "Pagos por clasificar",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply { description = "Aviso de cada pago nuevo sin categoría" },
        )
        nm.createNotificationChannel(
            NotificationChannel(
                CANAL_RECORDATORIO,
                "Recordatorio diario",
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply { description = "Resumen de las 9 pm si quedan pendientes" },
        )
    }

    fun puedeNotificar(ctx: Context): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(ctx, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        return NotificationManagerCompat.from(ctx).areNotificationsEnabled()
    }

    fun pago(ctx: Context, m: Movimiento) {
        val titulo = if (m.tipo == "entrada") "Entrada por clasificar" else "Pago por clasificar"
        val texto = listOfNotNull(
            ReglasRevision.metodo(m.subtipo),
            ReglasRevision.formatearBs(m.montoBs),
            ReglasRevision.hora(m.fecha),
        ).joinToString(" · ")
        mostrar(ctx, m.id.hashCode(), CANAL_PAGOS, titulo, texto, m.id)
    }

    fun recordatorio(ctx: Context, pendientes: Int) {
        val titulo = if (pendientes == 1) {
            "Tienes 1 movimiento por revisar"
        } else {
            "Tienes $pendientes movimientos por revisar"
        }
        mostrar(
            ctx, ID_RECORDATORIO, CANAL_RECORDATORIO, titulo,
            "Clasifícalos mientras los recuerdas", ABRIR_BANDEJA,
        )
    }

    fun prueba(ctx: Context) {
        mostrar(
            ctx, ID_PRUEBA, CANAL_PAGOS, "Notificación de prueba",
            "Así te avisaré de cada pago nuevo", ABRIR_BANDEJA,
        )
    }

    private fun mostrar(
        ctx: Context,
        id: Int,
        canal: String,
        titulo: String,
        texto: String,
        abrir: String,
    ) {
        if (!puedeNotificar(ctx)) return
        crearCanales(ctx)
        val intent = Intent(ctx, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_ABRIR, abrir)
        }
        val pi = PendingIntent.getActivity(
            ctx, id, intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val notificacion = NotificationCompat.Builder(ctx, canal)
            .setSmallIcon(R.drawable.ic_notificacion)
            .setColor(COLOR_ACENTO)
            .setContentTitle(titulo)
            .setContentText(texto)
            .setContentIntent(pi)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .build()
        try {
            NotificationManagerCompat.from(ctx).notify(id, notificacion)
        } catch (e: SecurityException) {
            // Permiso revocado justo ahora: no hay nada que hacer.
        }
    }
}
