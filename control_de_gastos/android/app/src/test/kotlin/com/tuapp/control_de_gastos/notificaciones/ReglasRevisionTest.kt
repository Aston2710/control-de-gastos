package com.tuapp.control_de_gastos.notificaciones

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.TimeZone

class ReglasRevisionTest {

    private fun mov(
        tipo: String = "salida",
        subtipo: String? = "enviado",
        categoria: String? = null,
        etiquetas: List<String> = emptyList(),
    ) = Movimiento("x", null, tipo, subtipo, 100.0, categoria, etiquetas, "")

    @Test
    fun avisaPagosYEntradasSinCategoria() {
        assertTrue(ReglasRevision.necesitaRevision(mov()))
        assertTrue(ReglasRevision.necesitaRevision(mov(categoria = "Sin categoría")))
        assertTrue(ReglasRevision.necesitaRevision(mov(categoria = "  ")))
        assertTrue(ReglasRevision.necesitaRevision(mov(tipo = "entrada", subtipo = "recibido")))
    }

    @Test
    fun noAvisaCategorizadosRechazadosNiManuales() {
        assertFalse(ReglasRevision.necesitaRevision(mov(categoria = "Novia")))
        assertFalse(ReglasRevision.necesitaRevision(mov(tipo = "rechazado", subtipo = "rechazado")))
        assertFalse(ReglasRevision.necesitaRevision(mov(tipo = "entrada", subtipo = null)))
        assertFalse(ReglasRevision.necesitaRevision(mov(etiquetas = listOf("manual"))))
    }

    @Test
    fun formateaBolivaresComoLaApp() {
        assertEquals("Bs. 1.500,00", ReglasRevision.formatearBs(1500.0))
        assertEquals("Bs. 14.222,25", ReglasRevision.formatearBs(14222.25))
        assertEquals("Bs. 0,50", ReglasRevision.formatearBs(0.5))
    }

    @Test
    fun parseaFechasDePostgrest() {
        TimeZone.setDefault(TimeZone.getTimeZone("America/Caracas"))
        val f = ReglasRevision.parsearFecha("2026-10-29T23:58:55+00:00")
        assertNotNull(f)
        // 23:58 UTC = 19:58 en Venezuela.
        assertEquals("19:58", ReglasRevision.hora(f))
        assertNotNull(ReglasRevision.parsearFecha("2026-10-30T00:00:06.723384+00:00"))
        assertNotNull(ReglasRevision.parsearFecha("2026-10-30T00:00:06Z"))
        assertNotNull(ReglasRevision.parsearFecha("2026-10-30 00:00:06+00"))
        assertNull(ReglasRevision.parsearFecha("basura"))
        assertNull(ReglasRevision.parsearFecha(null))
    }

    @Test
    fun isoUtcSirveParaFiltrarEnPostgrest() {
        assertEquals("1970-01-01T00:00:01.000+00:00", ReglasRevision.isoUtc(1000L))
    }

    @Test
    fun leeFilasConNulosYMontoComoTexto() {
        val m = ReglasRevision.desdeJson(
            JSONObject(
                """{"id":"a","fecha":"2026-10-29T20:29:14+00:00","tipo":"salida",
                "subtipo":null,"monto_bs":"7000.50","categoria":null,
                "etiquetas":["manual"],"creado_en":"2026-10-29T20:30:05.12+00:00"}""",
            ),
        )
        assertNull(m.subtipo)
        assertNull(m.categoria)
        assertEquals(7000.5, m.montoBs, 0.001)
        assertEquals(listOf("manual"), m.etiquetas)
        assertEquals("2026-10-29T20:30:05.12+00:00", m.creadoEn)
    }
}
