# Plan: sincronización con Binance (R3)

> Fecha: 2026-11-03 · Estado: **propuesta, pendiente de aprobación**
> Viabilidad verificada: ver `nuevas-funcionalidades.md` §R3 (Binance responde desde `sa-east-1`).
> Principio rector: **es dinero real. Ante cualquier duda, la función se detiene y avisa; nunca
> adivina, nunca corrige sola, nunca mueve fondos.**

---

## 1. Qué hace (y qué no hará nunca)

**Hace:** cada ~15–30 min lee tu historial de Binance (solo lectura) y registra lo nuevo en el
bolsillo de Binance (`ahorro_movimientos`), con el ID de Binance como clave única.

**No hará nunca:**
- Operar, comprar, vender, transferir ni retirar. El código **no implementa** ningún método que
  no sea `GET`, y solo admite una lista cerrada de rutas.
- Borrar ni modificar movimientos que registraste tú a mano.
- "Arreglar" diferencias de saldo: las muestra; tú decides.

## 2. La clave de API

| Regla | Cómo se cumple |
|---|---|
| **Solo lectura** | Al crearla en Binance se marca únicamente "Enable Reading". |
| **Se verifica en cada ejecución** | Antes de leer nada, la función consulta `GET /sapi/v1/account/apiRestrictions`. Si la clave tiene **cualquier** permiso extra (trading, retiros, transferencias internas, margin, futuros…), **se niega a correr**, no lee nada y registra una alerta. |
| **Nunca en la app ni en git** | Vive solo en `supabase secrets` (`BINANCE_API_KEY`, `BINANCE_API_SECRET`). La cargas **tú** desde el dashboard: ni siquiera pasa por este chat. |
| **Nunca en logs ni en la BD** | La función jamás imprime la clave, la firma ni la URL firmada. Los errores se registran sin cabeceras ni query firmada. |
| **Sin IP fija** | Las Edge Functions cambian de IP en cada llamada, así que no se puede restringir por IP. Compensación: solo lectura + verificación de permisos en cada ejecución. |
| **Rotación** | Procedimiento documentado (§7). Si se sospecha filtración: borrar la clave en Binance (efecto inmediato) y crear otra. |

## 3. Invocación y ejecución

- `pg_cron` llama a `sincronizar-binance` con `x-region: sa-east-1` (São Paulo). Si Binance
  responde **451** (región bloqueada), la función se detiene sin reintentar en otra región y avisa.
- La función exige JWT válido **y** una clave propia de invocación (`CRON_KEY`, igual que
  `procesar-correos`). Nadie más puede dispararla.
- Firma HMAC-SHA256 con `timestamp` tomado del reloj de Binance (`/api/v3/time`) y
  `recvWindow` corto (5 s). Sin dependencias externas para firmar (Web Crypto de Deno).
- **Límites de Binance:** respeta los pesos por minuto; ante **429** se detiene en ese ciclo,
  ante **418** (bloqueo temporal de IP) se detiene y avisa. Nunca reintenta en bucle.
- Una sola ejecución a la vez (bloqueo en BD): si un ciclo se solapa con otro, el segundo sale.

## 4. Datos y base de datos

Dos capas, para poder auditar todo:

1. **`binance_operaciones`** (nueva, solo `service_role`, la app no la ve): copia fiel de cada
   operación tal como la devolvió Binance (JSON crudo + tipo + ID de Binance). Clave única
   `(tipo, id_binance)` → reintentar nunca duplica. Solo se inserta, nunca se modifica.
2. **`ahorro_movimientos`** (ya existe): se inserta el movimiento derivado con
   `origen = 'binance'` y `id_externo` único. Columnas nuevas con migración + respaldo.

Además:
- **`sincronizacion_estado`** (nueva, la app la puede leer): última ejecución, resultado, error
  legible, saldo real de Binance vs. saldo calculado del bolsillo. La app muestra la diferencia
  si existe y avisa si la sincronización lleva tiempo fallando.
- Solo se sincronizan órdenes **completadas**. Pendientes o canceladas no generan movimiento.
- Montos con `numeric`, nunca `float`. Se guardan en la moneda que reporta Binance (USDT…).

## 5. Puesta en marcha por etapas (nada llega al bolsillo sin que lo revises)

1. **Etapa A — modo lectura en seco:** la función solo llena `binance_operaciones` y
   `sincronizacion_estado`. No toca `ahorro_movimientos`. Revisamos juntos que lo leído coincide
   con lo que ves en Binance.
2. **Etapa B — conciliación:** comparar con los movimientos que ya registraste a mano en el
   bolsillo y decidir el punto de corte (desde cuándo manda Binance) para no duplicar.
3. **Etapa C — escritura:** se activa la inserción en `ahorro_movimientos`, solo de operaciones
   posteriores al corte.
4. **Etapa D (opcional):** cruce P2P ↔ salida del banco por monto en Bs y hora.

Cada etapa se activa con un interruptor en la BD, no con un despliegue nuevo.

## 6. Revisión antes de desplegar
- `/security-review` sobre el código de la función antes de cada despliegue.
- Pruebas unitarias de: firma, verificación de permisos (rechaza claves con permisos de más),
  idempotencia (misma operación dos veces → un solo registro), manejo de 451/429/418.

## 7. Procedimientos
- **Crear la clave:** Binance → Gestión de API → Crear API (tipo "generada por el sistema") →
  dejar marcado **solo** "Enable Reading" → sin restricción de IP. Copiar API Key y Secret
  directamente a Supabase → Edge Functions → Secrets. No pegarlas en ningún otro sitio.
- **Rotar:** crear la nueva, actualizar los dos secrets, borrar la vieja en Binance.
- **Ante sospecha de filtración:** borrar la clave en Binance primero (corta todo al instante).
  Como es de solo lectura, lo máximo expuesto es el historial, nunca los fondos.

## 8. Decisiones del usuario (2026-11-03)
- **Diseño aprobado.** Se empieza por la Etapa A (lectura en seco).
- **Entradas:** sobre todo **P2P comprando con Bs**; también Binance Pay recibido y depósitos de
  cripto.
- **Salidas:** P2P vendiendo por Bs, Binance Pay / envíos y retiros a otra wallet.
- **Movimientos manuales:** conciliar primero (Etapa B) y decidir el corte juntos.

Endpoints de lectura necesarios (todos `GET`, firmados):

| Qué | Endpoint |
|---|---|
| Permisos de la clave | `/sapi/v1/account/apiRestrictions` |
| P2P compras y ventas | `/sapi/v1/c2c/orderMatch/listUserOrderHistory` (`tradeType` BUY / SELL) |
| Binance Pay (enviado y recibido) | `/sapi/v1/pay/transactions` |
| Depósitos de cripto | `/sapi/v1/capital/deposit/hisrec` |
| Retiros | `/sapi/v1/capital/withdraw/history` |
| Saldo real (conciliación) | `/sapi/v1/asset/get-funding-asset` (Funding) y `/api/v3/account` (Spot) |
