package com.tuapp.control_de_gastos

import android.Manifest
import android.annotation.SuppressLint
import android.app.AppOpsManager
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import com.tuapp.control_de_gastos.notificaciones.Notificador
import com.tuapp.control_de_gastos.notificaciones.PagosWorker
import com.tuapp.control_de_gastos.notificaciones.PrefsNotificaciones
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var canal: MethodChannel? = null

    /** Movimiento (o bandeja) a abrir porque se tocó una notificación. */
    private var aperturaPendiente: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        aperturaPendiente = intent?.getStringExtra(Notificador.EXTRA_ABRIR)
        canal = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL).apply {
            setMethodCallHandler(::atender)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        intent.getStringExtra(Notificador.EXTRA_ABRIR)?.let { canal?.invokeMethod("abrir", it) }
    }

    private fun atender(call: MethodCall, result: MethodChannel.Result) {
        val prefs = PrefsNotificaciones(this)
        when (call.method) {
            "activar" -> {
                prefs.url = call.argument<String>("url")
                prefs.clave = call.argument<String>("clave")
                prefs.revisionDesde = call.argument<Number>("desde")?.toLong() ?: 0L
                Notificador.crearCanales(this)
                PagosWorker.programar(this)
                result.success(null)
            }
            "estado" -> result.success(
                mapOf(
                    "notificaciones" to Notificador.puedeNotificar(this),
                    "bateria" to sinRestriccionDeBateria(),
                    "inicioAutomatico" to inicioAutomatico(),
                    "permisoPedido" to prefs.permisoPedido,
                ),
            )
            "pedirPermiso" -> {
                pedirPermiso(prefs)
                result.success(null)
            }
            "pedirExencionBateria" -> {
                pedirExencionBateria()
                result.success(null)
            }
            "abrirInicioAutomatico" -> {
                abrirInicioAutomatico()
                result.success(null)
            }
            "revisarAhora" -> {
                PagosWorker.revisarAhora(this)
                result.success(null)
            }
            "probar" -> {
                Notificador.prueba(this)
                result.success(null)
            }
            "apertura" -> {
                result.success(aperturaPendiente)
                aperturaPendiente = null
            }
            else -> result.notImplemented()
        }
    }

    /**
     * La primera vez muestra el diálogo del sistema. Si ya se pidió (Android no
     * lo vuelve a mostrar tras rechazarlo), abre los ajustes de notificaciones.
     */
    private fun pedirPermiso(prefs: PrefsNotificaciones) {
        if (Notificador.puedeNotificar(this)) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && !prefs.permisoPedido) {
            prefs.permisoPedido = true
            ActivityCompat.requestPermissions(
                this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001,
            )
            return
        }
        val ajustes = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            detallesDeLaApp()
        }
        abrir(ajustes)
    }

    private fun sinRestriccionDeBateria(): Boolean {
        val pm = getSystemService(PowerManager::class.java)
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    /**
     * Inicio automático de MIUI/HyperOS. No hay API pública: se consulta la
     * operación interna 10008 de AppOps por reflexión. `null` si no se puede saber
     * (otro fabricante o Xiaomi cambió la API).
     */
    private fun inicioAutomatico(): Boolean? {
        if (!Build.MANUFACTURER.equals("Xiaomi", ignoreCase = true)) return null
        return try {
            val ops = getSystemService(AppOpsManager::class.java)
            val metodo = AppOpsManager::class.java.getMethod(
                "checkOpNoThrow",
                Int::class.javaPrimitiveType,
                Int::class.javaPrimitiveType,
                String::class.java,
            )
            val modo = metodo.invoke(ops, OP_AUTOINICIO_MIUI, applicationInfo.uid, packageName) as Int
            modo == AppOpsManager.MODE_ALLOWED
        } catch (e: Exception) {
            null
        }
    }

    // App personal fuera de la Play Store: se permite pedir la exención directa.
    @SuppressLint("BatteryLife")
    private fun pedirExencionBateria() {
        if (sinRestriccionDeBateria()) return
        val directo = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
            .setData(Uri.parse("package:$packageName"))
        if (!abrir(directo)) abrir(detallesDeLaApp())
    }

    /** Pantalla de "Inicio automático" de HyperOS/MIUI; si no existe, la de la app. */
    private fun abrirInicioAutomatico() {
        val miui = Intent().setComponent(
            ComponentName(
                "com.miui.securitycenter",
                "com.miui.permcenter.autostart.AutoStartManagementActivity",
            ),
        )
        if (!abrir(miui)) abrir(detallesDeLaApp())
    }

    private fun detallesDeLaApp() =
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
            .setData(Uri.parse("package:$packageName"))

    private fun abrir(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (e: Exception) {
        false
    }

    companion object {
        private const val CANAL = "banktrack/notificaciones"
        private const val OP_AUTOINICIO_MIUI = 10008
    }
}
