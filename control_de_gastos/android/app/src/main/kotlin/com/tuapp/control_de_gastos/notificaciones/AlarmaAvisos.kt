package com.tuapp.control_de_gastos.notificaciones

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.SystemClock

/**
 * Alarma cada ~15 min que lanza una revisión urgente de [PagosWorker].
 *
 * Sustituye al trabajo periódico de WorkManager: en Android 15 el sistema le
 * añadía la condición "cargando" y lo aplazaba horas. Una alarma
 * `setAndAllowWhileIdle` no necesita permisos especiales; en reposo profundo
 * Android la limita a una cada ~9-15 min.
 *
 * También reprograma la alarma al reiniciar el teléfono o al actualizar la app.
 */
class AlarmaAvisos : BroadcastReceiver() {

    override fun onReceive(ctx: Context, intent: Intent) {
        if (intent.action == ACCION_REVISAR) PagosWorker.revisarUrgente(ctx)
        programar(ctx)
    }

    companion object {
        private const val ACCION_REVISAR = "com.tuapp.control_de_gastos.REVISAR_PAGOS"
        private const val INTERVALO_MS = 15 * 60 * 1000L

        /** Programa la próxima alarma (reemplaza la anterior si existía). */
        fun programar(ctx: Context) {
            val alarmas = ctx.getSystemService(AlarmManager::class.java)
            alarmas.setAndAllowWhileIdle(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                SystemClock.elapsedRealtime() + INTERVALO_MS,
                pendiente(ctx),
            )
        }

        private fun pendiente(ctx: Context): PendingIntent =
            PendingIntent.getBroadcast(
                ctx,
                0,
                Intent(ctx, AlarmaAvisos::class.java).setAction(ACCION_REVISAR),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
    }
}
