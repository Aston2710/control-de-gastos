# Nuevas funcionalidades y prioridades

> Fecha: 2026-10-30
> Estado: **propuesta, NO implementada.** Pendiente de aprobación por fases.
> Documentos relacionados: `docs/master-plan.md` (§8 roadmap) · `docs/persistencia-local.md` ·
> `documentation/BASE-DE-DATOS.md` · repo `banktrack-backend` (carpeta `edge/`)

---

## 0. Contexto actualizado: la ingesta ya corre sola

El backend Python local quedó reemplazado por **Supabase Edge Functions** (repo
`banktrack-backend`, commit `3924936`, carpeta `edge/`):

| Pieza | Qué hace |
|---|---|
| `procesar-correos` | Lee Gmail (etiqueta `BVC`), parsea, calcula comisión y tasas, inserta o enriquece por `referencia`. La invoca `pg_cron` **cada 5 minutos** con `CRON_KEY` (Vault: `edge_invoke_key`) |
| `api` | API REST (Hono) con Bearer `API_KEY`. La app no la usa |
| `gmail_tokens` | Token OAuth de Gmail (fila única, solo `service_role`), se refresca solo |

Consecuencias para la app:
- Un pago aparece en Supabase **≤ 5 min** después del correo. Notificaciones y saldo en vivo
  ya tienen sentido.
- Ya existe dónde correr lógica de servidor con secretos (Edge Functions + `supabase secrets`):
  es el lugar natural para Binance (F3) y para enviar notificaciones (F2).
- La app **no** se refresca sola: lee al abrir, al deslizar o tras editar (ver P2-c).

---

## 1. Diagnóstico con datos reales (279 transacciones, may–oct 2026)

### 1.1 Qué datos trae cada tipo de correo

| Subtipo | Identifica a quién | Nivel |
|---|---|---|
| `transferencia` | Teléfono **completo** + banco + **nombre del beneficiario** + concepto | Único |
| `pago_inmediato` | Teléfono **completo** + banco + concepto | Único |
| `enviado` (pago móvil) | Solo `****-*****89`: **2 últimos dígitos**. Sin banco ni nombre | Débil |
| `recibido` | Solo `celular_origen` enmascarado (2 dígitos) | Débil |
| `tarjeta` | `comercio` (texto completo, ej. `FARMALIANZA  CARABOBO`) + tarjeta | Único |
| `servicio` | Número de servicio completo | Único |

Un pago móvil `enviado` llega enmascarado, pero si después llega el correo de
`pago_inmediato` con la misma `referencia`, `enriquecerTransaccion` reemplaza la máscara por el
número completo y añade el banco (solo si coinciden los 2 últimos dígitos).

### 1.2 Por qué los pagos recientes quedan enmascarados

| Mes | `enviado` enmascarado | `enviado` con número completo | correos `pago_inmediato` | Sin categoría |
|---|--:|--:|--:|--:|
| 2026-06 | 0 | 24 | 7 | 25 |
| 2026-07 | 3 | 20 | 3 | 3 |
| 2026-08 | 13 | 9 | 1 | 0 |
| 2026-09 | 18 | 1 | 0 | 24 |
| 2026-10 | 24 | 0 | 0 | 10 |

**No es una regresión** (corrección del usuario, 2026-10-31). El correo con el número completo
llegaba solo cuando el usuario **lo solicitaba al banco**, o cuando el pago se procesaba como
transferencia. El pago móvil normal siempre llega anonimizado. Desde agosto se dejaron de
solicitar, y por eso los pagos recientes quedan como `****-*****89`.

Consecuencia: para los pagos móviles el caso normal es **solo 2 dígitos**, así que el puntaje de
confianza de R2 (§2) es el mecanismo principal, no un respaldo.

**Riesgo aparte que sí sigue en pie:** cuando `identificarTipo` devuelve `desconocido`,
`procesar-correos` marca el correo como leído y lo descarta sin rastro. Si el banco cambia un
formato, se pierden pagos en silencio.

### 1.2.1 Auditoría de la ingesta (2026-10-31, registros + BD)

Revisión día por día de los registros de `procesar-correos` desde que arrancó el cron
(2026-09-12, 14.076 ejecuciones) y de los campos en `transacciones`:

- **Correos no reconocidos: 0.** Ningún `❓ No reconocido` ni ciclo con ignorados en todo el periodo.
- **Campos incompletos: 0.** Toda transacción de correo tiene monto, fecha y su identificador por
  tipo. Las únicas sin `referencia` son `servicio` (29) y `rechazado` (5): el parser no la extrae
  para esos tipos (por diseño, pero sin referencia no hay deduplicación ni enriquecimiento posible).
- **Caídas de la ingesta** (los correos quedan sin leer y se recuperan en el siguiente ciclo bueno):
  - 2026-09-12 → 09-14: `invalid_client` y luego `Gateway Timeout` leyendo `gmail_tokens` (~40 h).
  - 2026-10-26 ~13:40: token revocado por la rotación de credenciales (~35 min).
  - 2026-10-19: un timeout de la API de tasas; ninguna transacción quedó sin tasa.
- **12 transacciones sin tasa USD/EUR** (2026-08-06 → 09-06), todas de la época del script manual:
  se procesaron un día después del pago y el código no guarda la tasa de otro día. Desde el cron,
  ninguna. Se pueden completar con `ingesta/importar_tasas_historicas.py` (tasas históricas).

**Límites de la auditoría:** los registros solo muestran lo que llegó a la función. Un correo
que **no recibió la etiqueta `BVC`** nunca llega y no deja rastro. Para descartarlo hay que revisar
Gmail directamente (script `auditar_bvc.py`, cuando las credenciales rotadas estén en la máquina).
Antes del 2026-09-12 no hay registros.

**Pendiente de verdad:** que nadie se entere de una caída. Hoy las caídas solo quedan en el
registro. Propuesta: guardar los correos no reconocidos (P0-b) y avisar si la ingesta falla N
ciclos seguidos (encaja con las notificaciones de R1.b).

### 1.3 Una persona, varios propósitos

La terminación 89 corresponde a **una sola persona** (un único número completo, Banco del
Caribe), pero sus pagos están categorizados como `Novia` (39), `GIM` (3), `propio` (3) y
`Saldo` (1). Los de `GIM` son transferencias de ~20 € mensuales.

**Conclusión de diseño:** identificar **a quién** (afiliado) y decidir **para qué** (categoría)
son dos problemas distintos. El afiliado resuelve el "a quién" con alta confianza. La categoría
sale de una categoría por defecto del afiliado, o de una sub-regla (ej. `transferencia` + ≈20 € →
`GIM`). Si nada encaja con seguridad, se sugiere en vez de asignar.

### 1.4 Colisiones reales de terminación
- La terminación **75** ya pertenece a **dos números distintos** (uno en Banco de Venezuela y otro
  en BVC), con categorías distintas. Es un conflicto real hoy.
- Con 2 dígitos hay 100 terminaciones. Con ~20 contactos frecuentes, la probabilidad de que al
  menos dos compartan terminación es alta (paradoja del cumpleaños). Las colisiones van a crecer.

---

## 2. Requerimientos

### R1 — Bandeja "Por revisar" + notificación tras cada pago (idea 1)
**Problema:** el KPI de "sin categoría" crece y, pasado el tiempo, no recuerdas a qué
corresponde cada pago.

- **R1.a Bandeja en la app:** lista de movimientos que necesitan atención (sin categoría, o con
  afiliación solo *sugerida*), contador visible en Inicio y acción rápida: elegir afiliado,
  categoría y concepto en una sola hoja. Desde el KPI de "sin categoría" se llega a la bandeja.
- **R1.b Notificación push:** cuando `procesar-correos` inserta un movimiento que **no** quedó
  resuelto por un afiliado con confianza alta, llega una notificación
  ("Pago de Bs. 2.000 a ****89 · ¿qué fue?"). Al tocarla se abre ese movimiento en edición.
  - Solo de pagos no resueltos. Los resueltos automáticamente no molestan.
  - Opcional: agrupar si llegan varios en un mismo ciclo.
  - Bonus: `alertas.ts` ya calcula si se superó el presupuesto y hoy solo lo escribe en el log.
    Puede usar el mismo canal.
- **Cómo funciona:** Firebase Cloud Messaging (FCM). La app registra su token en una tabla
  `dispositivos`. Una Edge Function envía la notificación con la API HTTP v1 de FCM. La
  credencial de Firebase vive en `supabase secrets`, nunca en la app.
- **Requiere aprobar:** proyecto de Firebase, dependencia `firebase_messaging` (y probablemente
  `flutter_local_notifications` para mostrarla con la app abierta), tabla `dispositivos` con su
  RLS/GRANT y un cambio en `procesar-correos` (backend).

### R2 — Afiliados con nivel de confianza (idea 2)
**Problema:** pagos repetidos a las mismas personas o comercios que hay que categorizar a mano
cada vez.

**Modelo propuesto** (tabla nueva `afiliados` en Supabase):
- `nombre` (ej. "Novia", "Farmalianza"), `tipo` (persona / comercio / servicio).
- **Identificadores:** teléfonos completos, terminación (2 dígitos), banco, nombre de
  beneficiario, texto de comercio, número de servicio. Puede tener varios.
- **Relleno por defecto:** categoría, concepto, etiquetas.
- **Sub-reglas opcionales de propósito:** subtipo + rango de monto (en Bs o €) → otra categoría
  o concepto. Ej.: `transferencia` + 18–24 € → `GIM`.
- En `transacciones`: columna `afiliado_id` + `afiliacion` (`confirmada` | `automatica` |
  `sugerida`). Por decidir (ver §4).

**Puntaje de confianza** (respuesta a "¿qué otro dato diferencia dos `**89`?"):

| Señal | Peso | Comentario |
|---|---|---|
| Teléfono completo igual | Decisivo | Identificador único |
| Comercio igual (texto normalizado) | Decisivo | Para tarjeta |
| Número de servicio igual | Decisivo | Para servicio |
| Nombre de beneficiario + banco | Decisivo | Para transferencias |
| Terminación de 2 dígitos | Base débil | Necesita apoyo de otras señales |
| **Exclusividad de la terminación** | Fuerte | Si solo un afiliado tiene esa terminación, sube mucho |
| **Historial** | Fuerte | % de pagos pasados con esa terminación confirmados para ese afiliado (hoy: 89 → Novia ~80%) |
| **Monto habitual** | Medio | Dentro del rango típico del afiliado. Montos redondos repetidos (2.000) ayudan |
| Subtipo | Medio | Ej.: a la novia por pago móvil, al gym por transferencia |
| Hora y día | Débil | Patrón horario o día del mes (pagos mensuales) |

Para un pago enmascarado **no existe ningún otro dato en el correo** que distinga dos personas
con la misma terminación: el correo de pago móvil solo trae monto, fecha, hora, referencia y la
máscara. La confianza sale del **contexto** (exclusividad, historial, monto, subtipo, hora). Si
para un pago puntual se solicita al banco el correo detallado, el enriquecimiento existente lo
completa y la regla pasa a ser decisiva.

**Umbrales:**
- **Alta** (señal decisiva, o terminación exclusiva + historial alto + monto típico) → se
  rellena solo (`afiliacion = automatica`) y no notifica.
- **Media** (terminación compartida, o señales en conflicto) → queda como **sugerencia** en la
  bandeja ("¿Novia? · 80%"), con un toque para confirmar.
- **Baja** → sin afiliado, va a la bandeja y notifica.

**Reglas:**
- **Nunca sobrescribir** lo que el usuario ya editó. Solo se rellenan campos vacíos o
  "Sin categoría".
- La evaluación corre **al insertar y también al enriquecer**: el número completo puede llegar
  en un segundo correo. Lugar: disparador de Postgres (`AFTER INSERT OR UPDATE OF
  contacto_destino, banco_destino, …`) o dentro de `procesar-correos`.
- **Aprender del usuario:** al categorizar un pago no reconocido desde la bandeja, ofrecer
  "¿Afiliar ****89 como Novia?". Al confirmar una sugerencia, el historial se refuerza.
- **Arranque con el historial:** proponer afiliados a partir de los contactos frecuentes ya
  categorizados (89 → Novia, 23 → mamá, 75 → chuche…). Así no se empieza de cero.
- **Pagos viejos:** aplicar las reglas a los "Sin categoría" existentes como *sugerencias*, no
  como asignación automática.

### R3 — Ahorro en Binance sincronizado (idea 3, opción elegida: API de solo lectura)
**Problema:** cada compra de USDT hay que registrarla a mano en el bolsillo de Binance.

- **Edge Function `sincronizar-binance`** con `pg_cron` (ej. cada 15–30 min). Consulta el
  historial de órdenes P2P, depósitos, retiros y Binance Pay.
- **Clave de API:** permisos **solo de lectura** (sin trading ni retiros). Guardada en
  `supabase secrets`. **Nunca en la app.** Si se filtra, se puede ver el historial pero **no
  mover dinero**.
- **Registro:** inserta en `ahorro_movimientos` del bolsillo Binance con `origen = 'binance'` y
  el ID de la orden de Binance como **clave única**. Reintentar no duplica.
- **Cruce banco ↔ P2P:** una compra P2P pagada en Bs es también una salida del banco.
  Emparejarlas por monto en Bs y hora cercana (ej. ±60 min). Al emparejar: la salida del banco
  queda categorizada como `Ahorro` y enlazada con el aporte en USDT realmente recibido. Encaja
  con R2: el vendedor P2P se resuelve sin afiliado.
- **Conciliación:** comparar el saldo real de Binance con la suma de movimientos del bolsillo y
  mostrar la diferencia si existe, en vez de ocultarla (regla #6).
- **✅ Verificación de bloqueo geográfico (2026-11-03):** la base de datos y las Edge Functions
  por defecto salen desde **Oregón, EE. UU.** (`us-west-2`), y Binance responde **451**. Forzando la
  región con la cabecera `x-region`, Binance responde **200** (`ping` y `sapi/v1/system/status`)
  desde `sa-east-1` (São Paulo), `eu-central-1`, `eu-west-3`, `ap-northeast-1` y `ap-southeast-1`.
  **Es viable**: `pg_cron` debe invocar `sincronizar-binance` con `x-region: sa-east-1`.
  La IP de salida cambia en cada llamada, así que la clave **no** se puede restringir por IP.
  La función de prueba `probar-binance` quedó desactivada (responde 410); falta borrarla
  desde el dashboard.
- **⚠️ Verificar antes de construir:**
  1. **Bloqueo geográfico:** Binance rechaza peticiones desde EE. UU. (HTTP 451). Hay que
     comprobar desde qué región salen las Edge Functions del proyecto. Si están bloqueadas, se
     necesita otra salida o la vía por correo.
  2. **Restricción por IP:** las Edge Functions no tienen IP fija, así que la clave no se puede
     restringir por IP. Confirmar que Binance permite claves de solo lectura sin restricción de
     IP y si las caduca.
  3. Qué datos devuelve de verdad el endpoint P2P (monto en VES, hora, estado) para el cruce.
- **Alternativa si la API no es viable:** parsear los correos de Binance en la misma
  `procesar-correos`, con otra etiqueta de Gmail. Sin claves nuevas, pero más frágil.

---

## 3. Prioridades

Criterio pedido: **gestión y puntos críticos > funcionalidades > apariencia**. Dentro de cada
nivel, primero lo que más reduce el dolor de "no sé a qué corresponde este pago".

### P0 — Puntos críticos y gestión

| # | Qué | Por qué ahora | Toca |
|---|---|---|---|
| **P0-a** | ~~Auditar la ingesta~~ ✅ hecho (§1.2.1): sin formatos rotos. Queda verificar en Gmail que ningún correo del banco se quede sin la etiqueta `BVC`, y completar las 12 tasas faltantes | Un correo sin etiqueta se pierde sin rastro | Gmail / script |
| **P0-b** | **No perder correos desconocidos:** guardarlos en una tabla `correos_no_reconocidos` (asunto, fecha, extracto) en vez de solo marcarlos como leídos | Hoy un cambio de formato del banco borra datos en silencio. Así P0-a no se repite sin aviso | Backend + migración |
| **P0-c** | **Actualizar la documentación** al modelo Edge Functions (`CLAUDE.md` de la app, memoria) | `CLAUDE.md` todavía dice que el backend corre local. Confunde cada sesión nueva | Docs |
| **P0-d** | **`android:allowBackup="false"`** | Una línea. Hoy los datos se respaldan en la nube de Google sin haberlo decidido | App |

### P1 — Funcionalidades que atacan el dolor principal

| # | Qué | Depende de |
|---|---|---|
| **P1-a** | **Bandeja "Por revisar"** (R1.a), con acceso desde el KPI de "sin categoría". Solo app, sin dependencias nuevas | — |
| **P1-b** | **Afiliados** (R2): tabla + puntaje + disparador + UI para afiliar desde un movimiento + arranque con el historial + sugerencias para los viejos | — |
| **P1-c** | **Notificación push** de pagos no resueltos (R1.b) | P1-b (para no notificar lo que ya se resolvió), aprobar Firebase |

### P2 — Funcionalidades

| # | Qué | Nota |
|---|---|---|
| **P2-a** | **Binance** (R3): primero la verificación (bloqueo geográfico, IP, datos P2P); luego la sincronización y el cruce | Empezar por la verificación de un día |
| **P2-b** | **Modo sin conexión C1** (`persistencia-local.md`) | Independiente |
| **P2-c** | **Refresco en vivo** con Supabase Realtime: la lista y el saldo se actualizan al entrar un pago | Ahora tiene sentido (ingesta cada 5 min). Complementa P1-c |
| **P2-d** | **Alerta de presupuesto por push** (reusar `alertas.ts`) | Requiere P1-c |
| **P2-e** | **Limpieza técnica** (F8): retirar `dio`, `flutter_secure_storage` y `lib/core/api/`; `/code-review` global; mensajes de error | — |

### P3 — Apariencia y extras

| # | Qué |
|---|---|
| P3-a | Nombre e icono de la app |
| P3-b | Selector de período Semana / Mes / Año, uso de `cierres_mensuales` |
| P3-c | Íconos por categoría, límites por categoría |
| P3-d | Accesibilidad (contraste, tamaños táctiles), pull-to-refresh en Estadísticas |

---

## 4. Decisiones pendientes del usuario

1. **P0-a/P0-b tocan el backend** (`banktrack-backend/edge`). ¿Luz verde? `CLAUDE.md` pide
   preguntar antes.
2. ✅ Resuelto: el correo detallado se solicita al banco; el pago móvil siempre llega anonimizado.
3. **Afiliados:** ¿columna `afiliado_id` en `transacciones` (relación limpia) o guardar el
   afiliado solo como etiqueta o concepto (sin cambiar el esquema)? Recomendación: columna.
4. **Afiliados:** ¿la evaluación corre en un disparador de Postgres (independiente del backend)
   o dentro de `procesar-correos`? Recomendación: disparador.
5. **Notificaciones:** ¿aprobar Firebase + `firebase_messaging`? ¿Una por pago o un resumen por
   ciclo?
6. **Binance:** ¿compras USDT por P2P con Bs? ¿También gastas desde Binance (Pay, tarjeta,
   envíos)? Define qué endpoints hacen falta.
