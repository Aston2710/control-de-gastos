# Base de datos — estructura y decisiones

> **Última actualización:** 2026-07-19
> Base: Supabase (PostgreSQL). La escribe el daemon backend (`banktrack-backend`)
> con la *service_role key*; la lee/edita la app Flutter con la *anon key*.

## Estado actual

Tres tablas **independientes** (sin llaves foráneas entre ellas hoy):

- **`transacciones`** — una sola tabla para *todos* los tipos, con un **discriminador**
  `tipo` (`entrada` / `salida` / `rechazado`) + `subtipo`
  (`recibido` / `enviado` / `transferencia` / `pago_inmediato` / `tarjeta` / `servicio` / `rechazado`).
- **`configuracion`** — 1 fila con ajustes (`limite_mensual_bs`, `limite_mensual_usd`,
  `alerta_porcentaje`, `moneda_principal`).
- **`cierres_mensuales`** — resúmenes agregados por mes.

### Columnas de `transacciones`

| Grupo | Columnas | Aplica a |
|---|---|---|
| **Comunes** | `id, fecha, tipo, subtipo, monto_bs, referencia, comision_bs, comision_fuente, categoria, nota, etiquetas, mes_corte, creado_en` + monedas (`tasa_dolar, monto_usd, tasa_euro, monto_eur`) | todos |
| `celular_origen` | | recibido |
| `contacto_destino` | | enviado, transferencia, pago_inmediato, servicio |
| `banco_destino, beneficiario, concepto` | | transferencia, pago_inmediato |
| `comercio, tarjeta_ultimos` | | tarjeta |

Es el patrón **Single Table Inheritance** (una tabla + campo de tipo). Las columnas
específicas quedan `NULL` en los tipos que no las usan (costo ~1 bit por NULL en Postgres).

---

## Decisión: mantener **una sola tabla** `transacciones`

Se evaluó *tabla por tipo* (7 tablas relacionadas) vs *tabla única con discriminador*.
**Decisión: mantener la tabla única.** Razones:

1. **Las consultas son casi todas *entre* tipos, no *por* tipo.** Dashboard, lista de
   Movimientos, totales del mes y desglose por categoría suman/listan todos los tipos juntos
   (`SELECT … ORDER BY fecha`). Con tablas separadas cada listado/total sería un `UNION ALL`
   de 7 tablas.
2. **La deduplicación/enriquecimiento vive de una sola tabla.** Un pago móvil (`enviado`) y su
   enriquecimiento (`pago_inmediato`) son subtipos distintos pero **la misma fila**, emparejados
   por `referencia` (misma referencia del banco en ambos correos). Con tablas separadas esto se
   rompería.
3. **El costo de columnas NULL es ~cero** en PostgreSQL.
4. **Escala diminuta:** ~74 filas en 2 meses → años de uso = pocos miles de filas.

El *table-per-type* solo se justifica con millones de filas o tipos que divergen radicalmente
(decenas de columnas propias). No es el caso.

> Regla operativa relacionada: el **orden físico de las filas no es confiable** (los `UPDATE` de
> enriquecimiento mueven la fila por MVCC, y los correos se procesan por lotes). Siempre consultar
> con `ORDER BY fecha DESC`. Existe el índice `idx_transacciones_fecha` para acelerarlo.

---

## Propuesta futura (NO implementada): tabla `categorias` con FK

La normalización que **sí aporta** aquí no es partir por tipo, sino extraer **tablas de dimensión**
que `transacciones` referencie por FK. La de mayor retorno es **`categorias`**.

**Problema que resuelve:** hoy `categoria` es texto libre (default `'Sin categoría'`, y las 74 filas
lo tienen igual). Una tabla dedicada da categorías **consistentes, editables y con estilo** (color/
icono) para las gráficas de las fases 4 y 5 del plan.

### Esquema propuesto

```sql
CREATE TABLE public.categorias (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nombre     text NOT NULL UNIQUE,
  color      text,                 -- hex para la UI, ej. '#6ec9d8'
  icono      text,                 -- nombre de icono para la app
  orden      int  DEFAULT 0,       -- orden de aparición en la UI
  creado_en  timestamptz DEFAULT now()
);

-- Nueva columna FK en transacciones (nullable durante la transición)
ALTER TABLE public.transacciones
  ADD COLUMN categoria_id uuid REFERENCES public.categorias(id);

CREATE INDEX idx_transacciones_categoria ON public.transacciones (categoria_id);
```

### Plan de migración de datos (seguro, sin pérdida)

1. Crear `categorias` y sembrar un set inicial + `'Sin categoría'`.
2. `ADD COLUMN categoria_id` (nullable) — no rompe nada existente.
3. Backfill: `UPDATE transacciones t SET categoria_id = c.id FROM categorias c
   WHERE c.nombre = t.categoria;`
4. La app pasa a leer/escribir `categoria_id`.
5. **Conservar** la columna `categoria` (texto) un tiempo como respaldo; eliminarla solo cuando
   todo consuma `categoria_id`.

### Seguridad (RLS) que habría que añadir

- `GRANT SELECT ON categorias TO anon;` + policy `SELECT USING (true)` (la app muestra la lista).
- Para reclasificar: `GRANT UPDATE (categoria_id) ON transacciones TO anon;` (hoy la app edita
  `categoria` texto; pasaría a `categoria_id`).
- Decidir si la app puede **crear** categorías (`INSERT` en `categorias` para `anon`) o si el set
  lo administra solo el dueño.

### Otras dimensiones (opcionales, menor prioridad)

- **`contactos`/beneficiarios** — directorio de a quién le pagas (`contacto_destino`,
  `beneficiario`) para historial por persona y nombres amigables.
- **`bancos`** — normalizar nombres inconsistentes tipo `"BANCO PROVINCIAL S.A. BANCO UNIV"`.
- Formalizar `cierres_mensuales` ↔ `transacciones` (hoy se unen solo por el texto del mes).

---

## Resumen de veredictos

| Opción | Veredicto |
|---|---|
| Tabla por tipo (7 tablas) | ❌ No — complica cada consulta, sin beneficio a esta escala |
| Tabla única `transacciones` (actual) | ✅ Mantener |
| Tablas de dimensión con FK (`categorias`, …) | ✅ Recomendado a futuro, empezando por `categorias` |
