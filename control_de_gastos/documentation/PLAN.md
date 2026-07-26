# Plan de desarrollo — App BankTrack (Flutter Android)

> **Estado:** propuesta inicial · pendiente de aprobación de cada fase.
> **Última actualización:** 2026-07-19

## Contexto y decisiones clave

- La app es **solo el frontend**. El backend (daemon Python) YA existe y **no se modifica**.
- **Cambio de arquitectura respecto al `CLAUDE.md` original:** la app se conecta **directo a Supabase**
  con `supabase_flutter`, NO a la API HTTP de Railway.
  - Motivo: Railway solo daba 30 días de hosting gratuito y está caído. El daemon ahora corre en
    la PC del usuario y se ejecuta manualmente cada cierto tiempo para llenar Supabase.
  - Consecuencia: los datos **no son en tiempo real**; la app muestra lo que haya en Supabase la
    última vez que se corrió el daemon. Es una app de *ver y enriquecer* gastos, no de captura.
- **Tres monedas:** Bs, USD (`$`) y EUR (`€`). El prototipo de diseño tiene selector `€ / $ / Bs`.
  Falta confirmar las columnas reales en Supabase (cómo se guarda el euro).
- **Diseño:** replicar el prototipo de `design/` (tema oscuro). El marco iOS del prototipo es solo
  mockup de presentación y **no** se replica en Android (se usa la barra de estado nativa).

### Tokens de diseño (extraídos del prototipo)

| Token | Valor |
|---|---|
| Fondo app | `#0e1215` |
| Fondo pantalla / tarjetas | `#12171b` / `#1b2228` |
| Acento turquesa (marca) | `#6ec9d8` |
| Entradas (verde) | `#7fd6a4` |
| Salidas (salmón/rojo) | `#ea9c8d` |
| Texto primario / secundario / tenue | `#e8edf0` / `#8b98a0` / `#5b6770` |
| Bordes tarjetas | `rgba(255,255,255,0.06)`, radio 20–26px |
| Pills / selectores | radio 99px |
| Fuente UI | **Manrope** |
| Fuente de montos/números | **Space Grotesk** |

Pantallas del prototipo: **Dashboard**, **Movimientos**, **Detalle**, **Añadir**, **Estadísticas**.

---

## Fase 0 — Seguridad Supabase (RLS) · ✅ *implementada (2026-07-19)*

Se aplicó la **opción (b): lectura pública + edición restringida** (confirmada por el usuario).

Contexto resuelto:
- Las tablas **no tienen columna `user_id`** → se descartó la opción (a) con Supabase Auth.
- El **daemon usa la `service_role key`** (bypass RLS), por eso sigue insertando sin cambios.
- La **app usa la `anon key`**, ahora limitada por RLS + permisos por columna.

Políticas aplicadas (migraciones `rls_anon_read_limited_write`):
- `transacciones`: `anon` puede `SELECT` y `UPDATE` **solo** en `concepto`, `categoria`, `nota`,
  `etiquetas`. Sin `INSERT` ni `DELETE`. No puede tocar montos, tasas ni tipos.
- `configuracion`: `anon` puede `SELECT` y `UPDATE` solo en límites/alerta/moneda.
- `cierres_mensuales`: `anon` **solo** `SELECT`.

**Verificado** con `has_column_privilege`: `anon` NO puede modificar `monto_bs`/`tipo`/`tasa_dolar`,
ni borrar, ni insertar. Dos WARN de advisors (`rls_policy_always_true` en los `UPDATE`) son
**esperados por diseño**: la restricción real es a nivel de columna (GRANT), no de fila, porque es
una base de un solo usuario sin `user_id`.

> **Nota (limpieza de datos, misma fecha):** se corrigió un desorden en `transacciones`. Los
> `pago_inmediato` se guardaban con `tipo='enriquecimiento'` como filas huérfanas que **no se
> contaban** en entradas/salidas (dinero perdido de los totales). Ahora `pago_inmediato` es una
> `salida` real (pago móvil, comisión 0.3% mín. 2 Bs). El *enriquecimiento* pasó a ser
> exclusivamente un `UPDATE` a la transacción existente (cuando llega otro correo del mismo pago
> con más datos), nunca una fila nueva. Se eliminó `'enriquecimiento'` del CHECK de `tipo`.

## Fase 1 — Fundaciones (sin datos)

- `pubspec.yaml`: `supabase_flutter`, `flutter_riverpod`, `go_router`, `freezed` +
  `json_serializable`, `fl_chart`, `intl`, `flutter_secure_storage`, fuentes Manrope /
  Space Grotesk (como assets o `google_fonts`).
- `ThemeData` Material 3 con los tokens de diseño.
- Utilidad de formato de moneda VE (`Bs. 1.234,56`) y para `$` / `€`.
- Estructura feature-first:
  `lib/core/` (tema, formato, cliente supabase) +
  `lib/features/{dashboard,movimientos,configuracion,estadisticas}/{data,domain,presentation}`.

**Verificación:** `flutter analyze` sin warnings + la app arranca en el Redmi con el tema aplicado.

## Fase 2 — Conexión + modelos

- Pantalla inicial para introducir **URL de Supabase + anon key** (guardadas en
  `flutter_secure_storage`), con validación de conexión.
- Modelos inmutables `Transaccion`, `Resumen`, `Configuracion`, `Cierre` con freezed, mapeando
  las **3 monedas**.
- Capa `data` con el cliente Supabase (queries por mes).
- Estados: cargando / error (con reintento) / vacío / con datos.

**Pendiente del usuario:** una **fila real** de `transacciones` para modelar las columnas.

**Verificación:** la app lee y muestra en crudo las transacciones de un mes real.

## Fase 3 — Dashboard

Réplica del prototipo: saludo + período, **selector `€ / $ / Bs`**, tarjeta de balance con
entradas/salidas, barra de presupuesto con alerta, gráfica de barras por período, donut por
categoría.

**Verificación:** cambiar moneda y período actualiza todo; comparar contra el prototipo.

## Fase 4 — Movimientos + Detalle + edición

Lista con filtro por subtipo, pantalla de detalle, y **edición** de
`concepto` / `categoria` / `nota` / `etiquetas` (UPDATE a Supabase). Tratamiento especial de
`rechazado` (el dinero no salió, pero la comisión de Bs. 2 sí se cobró).

**Verificación:** editar una categoría persiste en Supabase y se refleja al recargar.

## Fase 5 — Estadísticas + Configuración + Cierres

Desglose por subtipo (gráficas), edición de límites de presupuesto, e historial de cierres
mensuales.

---

## Reglas de trabajo

- Cada fase termina con `flutter analyze` limpio; se indica qué probar en el dispositivo antes
  de continuar. **No se avanza de fase sin confirmación explícita.**
- El `CLAUDE.md` se actualizará en la Fase 1 para reflejar el cambio a Supabase directo.
- No se agregan dependencias fuera de las listadas sin preguntar.
- No se generan datos falsos: si Supabase no responde, se muestra como error (mocks solo en tests).
