# Master Plan — BankTrack App (Flutter / Android)

> Creado: 2026-07-19 · **Última actualización: 2026-10-30** (estado verificado contra el código,
> commit `32e2bc5`)
> Proyecto: `control_de_gastos` (frontend Flutter)
> Backend: solo ingesta, hoy en **Supabase Edge Functions** (`procesar-correos` vía `pg_cron` cada
> 5 min; repo `banktrack-backend`, carpeta `edge/`). No se toca sin preguntar
> Documentos relacionados: `docs/nuevas-funcionalidades.md` (**prioridades vigentes**) ·
> `docs/mapa-categorias.md` · `docs/filtros-y-categorias-no-estadisticas.md` ·
> `docs/persistencia-local.md` · `documentation/BASE-DE-DATOS.md` · `design/template_decoded.html`

---

## 1. Contexto y objetivo

App Android (Flutter) para visualizar y enriquecer las transacciones bancarias personales
(banco BVC, Venezuela) que el backend ingesta desde correos y guarda en Supabase. La app se
conecta **directo a Supabase** (sin API intermedia) y además:

- edita los campos del usuario (`categoria`, `concepto`, `nota`, `etiquetas`),
- registra movimientos manuales,
- administra el **ahorro** (bolsillos y sus movimientos), que es 100% propio de la app.

Referencia visual: prototipo de Claude Design en `design/` (tema oscuro, tokens en §4).

### Estado actual (2026-10-30)
- **Fases 0–7: completas.** Fase 8 (pulido) pendiente.
- **Extras fuera del plan original, ya implementados:** ingreso manual, dinero disponible,
  euro, meta de ahorro, filtros avanzados, categorías "no contar", ahorro con bolsillos (§7).
- **Pendiente:** Fase 8 y el roadmap de §8 (modo sin conexión, etc.).

### Decisiones de alcance que cambiaron
| Qué | Antes | Ahora |
|---|---|---|
| **Añadir movimiento manual** | Fuera de alcance (sin endpoint POST) | ✅ Implementado: INSERT directo en Supabase con `email_id='manual-…'` |
| **Euro (€)** | Fuera de alcance | ✅ En el selector de moneda (Bs / $ / €), con aviso de que hay movimientos viejos sin euro |
| **Meta de ahorro** | Fase futura | ✅ Implementada (columnas en `configuracion`) |
| **Fix de enriquecimiento** | Pregunta abierta | ✅ Aplicado en la limpieza de datos del 2026-07-19 (`pago_inmediato` es `salida`; ver `documentation/PLAN.md`) |

### Sigue fuera de alcance
| Qué | Por qué |
|---|---|
| **Límites por categoría, presupuesto semana/año** | No hay campos en `configuracion`; no decidido |
| **Vista "Año" / selector de período** | Se esperaba más historial (`cierres_mensuales`) |
| **Tasas paralelas** | Las tasas son BCV (`ve.dolarapi.com`). El ahorro sí maneja USDT, pero en su propia unidad, sin convertir |

---

## 2. Arquitectura

- **Patrón**: feature-first — `lib/features/<feature>/` con capas `data / domain / presentation`.
- **Estado**: Riverpod 3 (`flutter_riverpod`; `StateProvider` vía `flutter_riverpod/legacy.dart`).
- **Datos**: `supabase_flutter` con la publishable key protegida por RLS. Sin login.
- **Modelos**: inmutables con `freezed` + `json_serializable` (parseo tolerante de numéricos en
  `lib/core/json/num_parsers.dart`).
- **Navegación**: `go_router` con shell de **5 pestañas**: Inicio, Movimientos, Añadir,
  Estadísticas, Ajustes.
- **Gráficas**: `fl_chart` (donut, barras).
- **Persistencia local**: `shared_preferences` — catálogo de categorías (`categorias_v1`) y moneda
  predeterminada (`moneda_app`). **Nada más es local** (ver §8.1).
- **Tasas**: `TasaService` consulta `ve.dolarapi.com` (BCV, campo `promedio`).
- **Errores**: sin conexión / error de Supabase / vacío. Toda pantalla tiene loading, error con
  reintento, vacío y con datos.

```
lib/
├── main.dart                  # init Supabase + ProviderScope (siembra la moneda guardada)
├── app/                       # app, router, main_shell, theme/
├── core/
│   ├── supabase/              # config (URL + publishable key), providers, mapeo de errores
│   ├── tasas/                 # TasaService (BCV)
│   ├── formato/               # moneda es-VE, fechas
│   ├── json/                  # parsers numéricos
│   ├── widgets/               # estados cargando / error / vacío
│   └── api/                   # ⚠️ código muerto de la etapa dio/Railway (retirar en F8)
└── features/
    ├── dashboard/             # dinero disponible, balance, presupuesto, meta, barras, donut, recientes
    ├── transacciones/         # movimientos + filtros, detalle, edición, añadir
    ├── categorias/            # catálogo local + flag "contar en estadísticas"
    ├── estadisticas/          # total gastado, comparación mes anterior, ranking
    ├── ajustes/               # moneda, presupuesto, alerta, saldo, ahorro base, meta, categorías
    └── ahorro/                # ahorro total, bolsillos y libro de movimientos
```

### Tablas de Supabase (rol `anon`)
| Tabla | Acceso | Usada por |
|---|---|---|
| `transacciones` | SELECT, UPDATE (campos del usuario), INSERT (solo manuales) | dashboard, transacciones, estadísticas, ahorro |
| `configuracion` | SELECT, UPDATE | dashboard, ajustes |
| `ahorro_bolsillos` | SELECT, INSERT, UPDATE, DELETE | ahorro |
| `ahorro_movimientos` | SELECT, INSERT, UPDATE, DELETE | ahorro |
| `cierres_mensuales` | SELECT | (sin uso todavía) |

Columnas añadidas a `configuracion` por la app: `saldo_base`, `saldo_fecha`, `meta_ahorro`,
`meta_ahorro_moneda`, `meta_ahorro_categoria`, y la base del ahorro total.
Esquema real: consultarlo con MCP `list_tables`, no asumir.

---

## 3. Dependencias

```yaml
dependencies:
  flutter_riverpod, supabase_flutter, go_router, fl_chart,
  freezed_annotation, json_annotation, google_fonts, shared_preferences
  dio                      # ⚠️ sin uso — retirar en F8
  flutter_secure_storage   # ⚠️ sin uso — retirar en F8 (o reutilizar si se cifra el caché, §8.1)
dev_dependencies:
  build_runner, freezed, json_serializable, flutter_lints
```

---

## 4. Diseño visual

### 4.1 Fuente de verdad
| Archivo | Qué es |
|---|---|
| `design/template_decoded.html` | **Fuente principal.** Markup de las pantallas (`data-screen-label`) + lógica del prototipo al final |
| `design/Control de Gastos (offline).html` | Export original (bundle); solo para re-decodificar |
| `design/template_raw.json` / `template_preview.txt` | Apoyo; el marco iOS NO se replica |

Regla: antes de construir o rediseñar una pantalla, abrir su bloque en `template_decoded.html`
y usarlo como especificación. Si contradice buenas prácticas Flutter/Material 3, señalarlo antes.
La pantalla de Ahorro no está en el prototipo: sigue los mismos tokens.

### 4.2 Tokens globales
- Fondo app `#0e1215` · fondo pantalla `#12171b` · tarjetas `#1b2228`
- Acento (turquesa) `#6ec9d8` · entradas `#7fd6a4` · salidas `#ea9c8d`
- Texto: primario `#e8edf0` · secundario `#8b98a0` · tenue `#5b6770`
- Bordes `rgba(255,255,255,0.06)` · radios 20–26px · pills radio 99
- Fuente UI **Manrope** · números **Space Grotesk**
- Moneda `Bs. 1.234,56` (es-VE). `$` y `€` siempre etiquetados como **BCV**.
- `rechazado`: advertencia explícita ("no salió el dinero, la comisión de Bs. 2 sí se cobró").

---

## 5. Uso de skills

| Skill | Cuándo |
|---|---|
| `dataviz` | Antes de cualquier gráfica nueva |
| `frontend-design` | Al crear o rediseñar pantallas/componentes |
| `run` | Al cerrar cada fase: probar en el dispositivo `ce5t9pu8uktst4be` |
| `/code-review` | Antes de cerrar fases grandes; global en F8 |

---

## 6. Fases del plan original

> Regla: al cerrar cada fase → `flutter analyze` + `flutter test` + prueba en dispositivo +
> **confirmación del usuario antes de seguir**. Commit en español por fase.

| Fase | Entregable | Estado |
|---|---|---|
| **F0** Fundaciones | Tema, router, widgets de estado | ✅ |
| **F1** Supabase | `supabase_flutter` inicializado, mapeo de errores, sin login | ✅ |
| **F2** Datos | Modelos `Transaccion` / `Configuracion`, repositorios | ✅ |
| **F3** Movimientos + Detalle | Historial completo agrupado por mes, detalle con comisión y regla de `rechazado` | ✅ |
| **F4** Categorías + edición | Catálogo local (CRUD + reordenar), selector, edición de los 4 campos; renombrar/eliminar reasignan en todo el historial | ✅ |
| **F5** Dashboard | Selector de mes y moneda, balance, presupuesto con alerta, barras por semana, donut, recientes | ✅ (sin selector de período, ver §8.4) |
| **F6** Estadísticas | Total gastado, comparación % vs mes anterior, ranking por categoría | ✅ |
| **F7** Ajustes | Moneda predeterminada, límites Bs/$, umbral de alerta, gestión de categorías | ✅ |
| **F8** Pulido y cierre | Ver abajo | ⏳ **Pendiente** |

### Fase 8 — Pulido y cierre (pendiente)
- Pull-to-refresh en **Estadísticas** (ya existe en Inicio, Movimientos y Ahorro).
- Caché en memoria por mes (evitar consultas repetidas al cambiar de pestaña).
- Accesibilidad básica: contraste, tamaños táctiles.
- Mensajes de error finos en español en toda pantalla.
- Retirar `dio`, `flutter_secure_storage` (si no se usa para §8.1) y `lib/core/api/`.
- **Nombre e icono de la app** — hoy `android:label="control_de_gastos"` e icono por defecto.
  Pregunta abierta al usuario.
- `/code-review` global + `flutter test` completo.

---

## 7. Extras implementados (fuera del plan original)

| Extra | Resumen | Detalle |
|---|---|---|
| **Ingreso manual** | Pestaña "Añadir": entrada/gasto en Bs; calcula USD y EUR con tasas BCV del día; INSERT con `email_id='manual-…'`, `etiquetas=['manual']` | — |
| **Dinero disponible** | `saldo_base` + movimientos posteriores a `saldo_fecha` − comisiones (incluidos rechazados). Editable desde la app | `filtros-y-categorias-no-estadisticas.md` §2.2, §5 |
| **Euro** | Tercera moneda del selector; aviso de movimientos sin euro | — |
| **Meta de ahorro** | Monto + moneda + categoría que cuenta; tarjeta con progreso en Inicio | — |
| **Filtros de Movimientos** | Tipo, solo tarjeta, categoría, rango de fechas, ocultar "no cuenta" | `filtros-y-categorias-no-estadisticas.md` |
| **Categorías "no contar"** | Flag por categoría que la saca de saldo, balance, donut, estadísticas y recientes | `filtros-y-categorias-no-estadisticas.md` |
| **Refresco del saldo** | El pull-to-refresh de Inicio también recarga el historial completo | ídem §8 (A) |
| **Ahorro total** | Patrimonio acumulado (en € BCV), intercambio de cuenta Banco / Ahorro en Inicio | commits `f2aedf0`, `614a28f` |
| **Bolsillos de ahorro** | Pantalla Ahorro: bolsillos (efectivo, Binance…) en su propia moneda, libro de aportes/retiros con fecha y hora. El saldo de cada bolsillo es la suma de sus movimientos | commits `6d089ef`, `32e2bc5` · `CLAUDE.md` |

---

## 8. Roadmap pendiente

> **El orden de trabajo vigente está en `docs/nuevas-funcionalidades.md` §3** (P0 críticos →
> P1 → P2 → P3). Incluye las ideas nuevas (afiliados, bandeja "Por revisar", notificaciones,
> Binance). El pago móvil siempre llega anonimizado (2 dígitos); el número completo solo llega si
> se solicita al banco. Abajo, el detalle de los pendientes previos.

### 8.1 Modo sin conexión — analizado, no implementado
Ver `docs/persistencia-local.md`. Hoy, sin internet, la app muestra error y nada más.
- **C1 — Caché de lectura** (recomendada primero): snapshot local de transacciones,
  configuración y tasas; arranque instantáneo; aviso "Sin conexión · datos del …"; edición
  deshabilitada sin conexión; corregir los textos "tasa de hoy".
- **C2 — Bloqueo con huella** (opcional, requiere `local_auth`).
- **C3 — Cola de escritura** (opcional, más adelante).
- Verificar antes en modo avión que `Supabase.initialize` no bloquea el arranque.
- Hay 4 decisiones abiertas en `persistencia-local.md` §10.

### 8.2 Seguridad rápida
- `android:allowBackup="false"` en el manifiesto (una línea; hoy Android respalda los datos a la
  nube de Google por defecto).

### 8.3 Saldo que se actualiza solo
Opción (B) de `filtros-y-categorias-no-estadisticas.md` §8: recargar al volver a la app
(lifecycle) o suscripción Supabase Realtime. Como la ingesta ya corre cada 5 min, Realtime gana
sentido (P2-c en `nuevas-funcionalidades.md`).

### 8.4 Del diseño, aplazado
- Selector de período Semana / Mes / Año en el Dashboard.
- Límites de presupuesto por categoría y presupuesto semanal/anual.
- Íconos por categoría (hoy color + inicial).
- Uso de `cierres_mensuales` (histórico anual).

### 8.5 Base de datos (propuestas, no implementadas)
Ver `documentation/BASE-DE-DATOS.md`: tabla `categorias` con FK (hoy el catálogo es local y la
relación es por nombre), y opcionalmente `contactos` y `bancos`.

### 8.6 Referencias sin documentar
`persistencia-local.md` menciona un roadmap "**A2 histórico**" y "**B arrastre del saldo**" que
no está escrito en ningún documento. Pendiente de que el usuario confirme qué eran.

---

## 9. Riesgos y mitigaciones

| Riesgo | Mitigación |
|---|---|
| Publishable key visible en el APK (cualquiera puede leer la base) | Aceptable en app personal. Si se publica → Supabase Auth con RLS por `auth.uid()` |
| RLS bloquea una operación nueva | Verificar políticas del rol `anon` con MCP antes de cada operación nueva |
| Categorías locales vs nombres en Supabase | Relación por nombre; renombrar/eliminar reasigna en todo el historial. Riesgo si se usa otro dispositivo (→ §8.5) |
| Movimientos viejos sin euro | Aviso visible en la UI cuando la moneda es € |
| Sin conexión no se ve nada | §8.1 |

---

## 10. Preguntas abiertas para el usuario

1. ✅ Arquitectura: Supabase directo, sin login.
2. ✅ Decisiones de categorías (catálogo vacío inicial, color + inicial, reasignar al eliminar,
   migrar al renombrar en todo el historial).
3. ✅ Fix de enriquecimiento: aplicado.
4. ⏳ Nombre e icono definitivos de la app (F8).
5. ⏳ Modo sin conexión: decisiones de `persistencia-local.md` §10.
6. ⏳ Saldo automático: lifecycle o Realtime (§8.3).
7. ⏳ Qué eran "A2 histórico" y "B arrastre del saldo" (§8.6).
8. ⏳ Decisiones de `nuevas-funcionalidades.md` §4 (backend, afiliados, Firebase, Binance).
