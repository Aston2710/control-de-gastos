# Master Plan — BankTrack App (Flutter / Android)

> Fecha: 2026-07-19
> Proyecto: `control_de_gastos` (frontend Flutter)
> Backend: existente, NO se toca (contrato cerrado en `CLAUDE.md`)
> Documentos relacionados: `docs/mapa-categorias.md` · `design/template_decoded.html` ·
> `banktrack-backend/.md/plan-fix-enriquecimiento.md`

---

## 1. Contexto y objetivo

App Android (Flutter) para visualizar y enriquecer las transacciones bancarias personales
(banco BVC, Venezuela) que el backend ya ingesta automáticamente desde correos y guarda en
Supabase. La app es **solo frontend**: lee vía API REST y edita únicamente los 4 campos
permitidos (`categoria`, `concepto`, `nota`, `etiquetas`).

Referencia visual: prototipo de Claude Design en `design/` (6 pantallas, tema oscuro).
Se replica su estética con los tokens ya extraídos (§4).

### Estado actual
- **App**: scaffold recién creado — solo existe `lib/main.dart`; ninguna dependencia del stack
  instalada aún.
- **Backend/API**: en producción (Railway), 9 endpoints, auth por Bearer API_KEY.
- **Datos**: ~74 transacciones, 2 meses de historial, todo sin categorizar (ese es el trabajo
  de esta app).

### Fuera de alcance (decidido)
| Qué | Por qué |
|---|---|
| **Euro (€)** | El backend empezó a guardar `monto_eur` hace poco; el histórico está vacío y no es corregible. El selector de moneda queda en **Bs / $** |
| **Añadir movimiento manual** | El modelo es solo-ingesta desde correos; no existe endpoint POST. Se elimina la pantalla "Añadir" del diseño (decisión de producto pendiente de revisión futura) |
| **Límites por categoría, meta de ahorro, presupuesto semana/año** | Requieren campos nuevos en `configuracion` (backend). Fase futura, previa aprobación |
| **Vista "Año" en barras** | Solo hay 2 meses de historial; se habilita cuando existan datos (`/cierres`) |
| **Tasas paralelas (Binance etc.)** | La API solo da BCV. El `$` de la app es **dólar BCV** y la UI debe etiquetarlo así |

---

## 2. Arquitectura (según `CLAUDE.md`)

- **Patrón**: feature-first — `lib/features/<feature>/` con capas `data / domain / presentation`.
- **Estado**: Riverpod (`flutter_riverpod`).
- **Datos**: `supabase_flutter` (SDK oficial) — acceso DIRECTO a Supabase con la publishable key
  protegida por RLS. No hay API backend (ver `CLAUDE.md` → "Datos").
- **Modelos**: inmutables con `freezed` + `json_serializable`.
- **Navegación**: `go_router` (shell con bottom-nav de 4 tabs: Inicio, Movs, Stats, Ajustes).
- **Gráficas**: `fl_chart` (donut, barras).
- **Persistencia local**: `shared_preferences` — catálogo de categorías (ver mapa-categorias.md).
- **Errores**: toda operación distingue sin conexión / error de Supabase (`PostgrestException`) /
  vacío. Toda pantalla tiene estados: loading, error (con retry), vacío, con datos.

```
lib/
├── main.dart                  # init Supabase + ProviderScope
├── app/                       # MaterialApp, router, tema
│   ├── router.dart
│   └── theme/                 # tokens del diseño (§4)
├── core/
│   ├── supabase/              # supabase_config (URL + anon key), cliente, excepciones
│   ├── formato/               # moneda es-VE (Bs. 1.234,56), fechas
│   └── widgets/               # tarjeta base, pill selector, estados (loading/error/vacío)
└── features/
    ├── dashboard/             # balance, presupuesto, barras, donut, recientes
    ├── transacciones/         # lista con filtros, detalle, edición 4 campos
    ├── categorias/            # catálogo local (ver mapa-categorias.md)
    ├── estadisticas/          # total gastado, ranking por categoría
    └── ajustes/               # moneda, límite mensual, alerta %, gestión categorías
```

### Tablas de Supabase que consume cada feature (vía RLS rol `anon`)
| Feature | Acceso |
|---|---|
| dashboard | `transacciones` (SELECT del mes) · `configuracion` (SELECT). Resumen se calcula en cliente |
| transacciones | `transacciones` (SELECT del mes; filtro por `subtipo`/`tipo` en cliente) · UPDATE de `categoria`/`concepto`/`nota`/`etiquetas` |
| estadisticas | `transacciones` (SELECT del mes; agrupar por `categoria` en cliente) |
| ajustes | `configuracion` (SELECT + UPDATE) |
| (futuro) año | `cierres_mensuales` (SELECT) |

> Esquema real de columnas: se obtiene con las herramientas MCP de Supabase (`list_tables`),
> ya conocido — no hay que pegar JSON manualmente.

---

## 3. Dependencias a instalar (aprobar en Fase 0)

```yaml
dependencies:
  flutter_riverpod          # instalado
  supabase_flutter          # ← acceso directo a Supabase (reemplaza el enfoque dio/API)
  freezed_annotation        # instalado
  json_annotation           # instalado
  go_router                 # instalado
  fl_chart                  # instalado
  shared_preferences        # ← se añade en F4 (catálogo de categorías)
  google_fonts              # instalado (Manrope + Space Grotesk)
dev_dependencies:
  build_runner              # instalado
  freezed                   # instalado
  json_serializable         # instalado
```
Estado (2026-07-19): el stack ya está instalado. Falta **`supabase_flutter`** (se añade al
iniciar la Fase 1) y `shared_preferences` (F4). `dio` y `flutter_secure_storage` se instalaron
antes del giro a Supabase directo y quedan **sin uso** (se retiran más adelante).

---

## 4. Diseño visual (fuente de verdad y especificaciones)

### 4.1 Fuente de verdad del diseño

Todo el diseño sale de los archivos en `design/` — NO de suposiciones ni de Material defaults:

| Archivo | Qué es | Cómo usarlo |
|---|---|---|
| `design/template_decoded.html` | **Fuente principal.** Markup legible de las 6 pantallas + la lógica del prototipo (`<script type="text/x-dc">` al final, con `state`, `CATS`, `SHARES`, `PERIODS`, `RATES`) | Leerlo directamente. Cada pantalla está marcada con `data-screen-label="..."` |
| `design/Control de Gastos (offline).html` | Export original de Claude Design (bundle empaquetado base64+gzip) | Solo para re-decodificar si el decoded se pierde; no se lee directo |
| `design/template_raw.json` / `template_preview.txt` | Markup crudo / marco iOS del mockup | Apoyo; el marco iOS es decoración y NO se replica |

Pantallas en `template_decoded.html` (por `data-screen-label`):
`Dashboard final` · `Movimientos` · `Detalle de transacción` · `Añadir movimiento` (descartada,
ver §1) · `Estadísticas por categoría` · `Ajustes`.

**Regla:** antes de construir cada pantalla (F3–F7), abrir su bloque en `template_decoded.html`
y extraer de ahí: estructura, jerarquía, espaciados, tamaños de fuente, radios y colores de ese
bloque. Los estilos están inline en el markup — son la especificación exacta. La lógica de
interacción (qué pasa al tocar una barra, cómo se pinta la selección, fórmulas de % de
presupuesto) está en el script final del mismo archivo. Si algo del prototipo contradice una
buena práctica Flutter/Material 3, señalarlo y proponer alternativa ANTES de implementar
(regla de `CLAUDE.md`).

### 4.2 Tokens globales (extraídos del prototipo)

- Fondo app `#0e1215` · fondo pantalla `#12171b` · tarjetas `#1b2228`
- Acento marca (turquesa) `#6ec9d8` · entradas `#7fd6a4` · salidas `#ea9c8d`
- Texto: primario `#e8edf0` · secundario `#8b98a0` · tenue `#5b6770`
- Bordes tarjeta `rgba(255,255,255,0.06)` · radios 20–26px · pills radio 99
- Fuente UI: **Manrope** · montos/números: **Space Grotesk**
- Formato moneda: `Bs. 1.234,56` (punto miles, coma decimal, es-VE). El símbolo `$` siempre
  acompañado de la aclaración **BCV** (ej. subtítulo "tasa BCV" en el selector o tooltip).
- El marco iOS del prototipo es decoración — NO replicarlo en Android.
- Reglas de dominio visuales: `entrada` verde, `salida` salmón/neutro, `rechazado` con
  advertencia explícita ("no salió el dinero, la comisión de Bs. 2 sí se cobró").
- `tipo='enriquecimiento'`: tratarlo como `salida` en la UI mientras el fix del backend se
  aplica (ver `plan-fix-enriquecimiento.md`); no mostrar la palabra "enriquecimiento" al usuario.

---

## 5. Uso de skills durante el desarrollo

| Skill | Cuándo invocarla | Fases |
|---|---|---|
| **`dataviz`** | ANTES de escribir cualquier gráfica (donut de categorías, barras por período, barra de presupuesto, ranking). Da la guía de color/forma/accesibilidad para `fl_chart` | F4, F6 |
| **`frontend-design`** | Al construir el tema y los componentes base, para que la traducción prototipo→Flutter mantenga intención visual y no quede genérica Material | F1, F4–F7 |
| **`run`** | Al final de cada fase para lanzar la app en el dispositivo (`ce5t9pu8uktst4be`) y verificar el cambio real, no solo tests | Todas |
| **`/code-review`** (skill `review`/code-review) | Antes de cerrar fases grandes (F4, F5) | F4, F5 |

Regla: la skill se invoca en la sesión de implementación correspondiente, antes de escribir el
código que cubre.

---

## 6. Fases de implementación

> Regla de trabajo: al cerrar cada fase → `flutter analyze` (cero warnings nuevos) +
> `flutter test` + prueba manual en dispositivo + **confirmación del usuario antes de seguir**.
> Commit en español por fase (ej. `feat: dashboard con resumen mensual`).
> En toda fase con UI (F3–F7): abrir primero el bloque de la pantalla en
> `design/template_decoded.html` (§4.1) y usarlo como especificación — no diseñar de memoria.

### Fase 0 — Fundaciones del proyecto
**Entregable:** proyecto compilando con el stack completo.
- Aprobar e instalar dependencias (§3).
- Estructura de carpetas (§2), `analysis_options` estricto.
- Tema oscuro con los tokens (§4) + fuentes Manrope/Space Grotesk.
- `go_router` con shell de 4 tabs vacíos (Inicio, Movs, Stats, Ajustes).
- Cliente base + excepciones tipadas (SinConexion, NoAutorizado, ServidorCaido, RespuestaVacia).
- Widgets de estado reutilizables: loading, error+retry, vacío.
**Verificar:** app corre en el Xiaomi con los 4 tabs y el tema aplicado.
**Estado:** ✅ COMPLETA (analyze + test en verde; falta prueba en dispositivo).

### Fase 1 — Conexión a Supabase (sin login)
**Entregable:** app inicializada contra Supabase, lista para leer/editar datos.
- `flutter pub add supabase_flutter`.
- `lib/core/supabase/supabase_config.dart` con URL + publishable key (segura de incluir).
- `Supabase.initialize(...)` en `main()` antes de `runApp`.
- Provider del cliente Supabase; helper que mapea `PostgrestException`/sin conexión a los
  errores tipados ya existentes.
- **Sin pantalla de login** (app personal; RLS del rol `anon` acota el acceso).
**Verificar:** una consulta de prueba a `transacciones` del mes actual devuelve datos reales
(smoke test en dispositivo/log).

### Fase 2 — Modelos y capa de datos
**Entregable:** repositorios de transacciones y configuración con modelos `freezed`.
- Esquema real ya conocido vía MCP `list_tables` (no hay que pegar JSON).
- Modelos: `Transaccion`, `Configuracion` (y `Resumen`/`Estadistica` calculados en cliente).
- Repos sobre el cliente Supabase con manejo de errores tipados; tests con mocks (solo en tests).
**Verificar:** `flutter test` verde; smoke test leyendo el mes actual desde Supabase.

### Fase 3 — Movimientos + Detalle (lectura)
**Entregable:** pantallas Movimientos y Detalle del diseño, con datos reales.
- Lista del mes: chip inicial + concepto (o fallback legible por subtipo), fecha relativa,
  monto Bs/$ con color por tipo. Filtros pill: Todo / Gastos / Entradas.
- Selector de mes (mes actual por defecto, navegar a meses previos).
- Detalle: monto grande, tipo, fecha, método (derivado de `subtipo` + `tarjeta_ultimos` /
  `banco_destino`), referencia, comisión (con la regla de `rechazado` bien explícita).
- Estados loading/error/vacío en ambas pantallas.
**Verificar:** los 74 movimientos reales se ven y filtran correctamente en el dispositivo.

### Fase 4 — Categorías + edición (el corazón del producto)
**Entregable:** todo `docs/mapa-categorias.md` (fases 1–5 de ese documento).
- Catálogo local (semilla de 6 + "Sin categoría"), gestión CRUD en Ajustes.
- Selector de categoría en Detalle → UPDATE de `categoria` en `transacciones` (Supabase).
- Edición de `concepto`, `nota` y `etiquetas` en el mismo formulario de edición.
- Skills: `frontend-design` para el selector/chips; `/code-review` al cerrar.
- **Resolver antes las 4 decisiones abiertas de mapa-categorias.md §8** (renombrar/migrar,
  eliminar/reasignar, color+inicial vs ícono, alcance del selector).
**Verificar:** categorizar un pago real y confirmar que persiste tras recargar; renombrar y
eliminar categorías según las reglas decididas.

### Fase 5 — Dashboard
**Entregable:** pantalla Inicio del diseño con datos reales.
- Header: mes + saludo. Selector de moneda **Bs / $** (pills; "$ = BCV" visible).
- Tarjeta balance: balance del mes, entradas y salidas (calculado en cliente desde `transacciones`).
- Presupuesto mensual: barra de progreso + % utilizado + alerta al superar
  `alerta_porcentaje` (de la tabla `configuracion`).
- Selector período **Semana / Mes** (Año oculto hasta tener historial).
- Barras de gasto por día (semana) / por semana (mes), tocables con detalle de barra
  seleccionada — skill `dataviz` antes de construirlas.
- Donut por categoría + lista de categorías (usa catálogo de F4; agrupación cliente).
- Recientes (últimos 3) + "Ver todo" → tab Movimientos.
**Verificar:** números cuadran contra la BD (spot-check con 2-3 movimientos conocidos).

### Fase 6 — Estadísticas
**Entregable:** pantalla Estadísticas del diseño.
- Total gastado del período + comparación (si `cierres_mensuales` da datos, si no ocultar tendencia).
- Ranking por categoría con barras de proporción (skill `dataviz`).
- Selector de moneda y período coherente con el Dashboard (estado compartido via Riverpod).
**Verificar:** el ranking coincide con el donut del Dashboard.

### Fase 7 — Ajustes
**Entregable:** pantalla Ajustes del diseño (recortada a lo que los datos soportan).
- Moneda predeterminada (Bs/$) — persistida localmente.
- Límite mensual (Bs y USD) y umbral de alerta % → UPDATE de `configuracion` (Supabase).
- Gestión de categorías (entrada a la pantalla de F4).
- Lo no soportado (presupuesto semana/año, meta ahorro, límites por categoría) NO se muestra.
**Verificar:** cambiar límite y verlo reflejado en la barra de presupuesto del Dashboard.

### Fase 8 — Pulido y cierre
**Entregable:** app estable lista para uso diario.
- Pull-to-refresh en listas; caché en memoria por mes (evitar llamadas repetidas al cambiar tab).
- Revisión de accesibilidad básica (contraste ya favorable por el tema, tamaños táctiles).
- Manejo fino de errores: mensajes en español es-VE, distinción de los 4 tipos en toda pantalla.
- `/code-review` global + `flutter test` completo.
- Icono y nombre de app ("BankTrack" o el que defina el usuario — preguntar).

---

## 7. Dependencias entre fases y con el backend

```
F0 → F1 → F2 → F3 → F4 → F5 → F6 → F7 → F8
                     ↑
     (F4 necesita las 4 decisiones de mapa-categorias.md §8)
```

- **Fix de enriquecimiento (backend)**: independiente de la app, pero conviene aplicarlo antes
  de F5 para que los totales del dashboard no excluyan pagos inmediatos huérfanos
  (ver `banktrack-backend/.md/plan-fix-enriquecimiento.md`). Mientras tanto la UI trata
  `enriquecimiento` como salida (§4).
- **Datos/arquitectura**: RESUELTO — acceso directo a Supabase con la publishable key + RLS
  (ver `CLAUDE.md` → "Datos"). No depende del despliegue del backend.

## 8. Riesgos y mitigaciones

| Riesgo | Mitigación |
|---|---|
| Publishable key visible en el APK | Aceptable para app personal; RLS acota a SELECT/UPDATE. Si se publica → Supabase Auth |
| RLS bloquea una operación no prevista | Verificar políticas del rol `anon` con MCP antes de cada operación nueva |
| Donut vacío al inicio (todo "Sin categoría") | Estado vacío con CTA "categoriza tus pagos" en vez de gráfica gris |
| Poco historial (2 meses) | Ocultar "Año" y tendencias sin datos, no simular |
| Datos sucios (`beneficiario="Transferencia"`, bancos truncados) | Fallbacks legibles en UI; el fix real es del parser (backend, plan aparte) |

## 9. Definición de "terminado" (v1)

- Las 5 pantallas construidas (Inicio, Movimientos, Detalle, Estadísticas, Ajustes) fieles al
  prototipo, en español es-VE, doble moneda Bs/$ (BCV).
- Puedo: ver mis movimientos reales del mes, abrir cualquiera, ponerle categoría/concepto/nota/
  etiquetas de mi catálogo propio, ver el donut y ranking reflejarlo, controlar mi presupuesto
  mensual con alerta, y todo sobrevive reinicios de app.
- `flutter analyze` limpio, `flutter test` verde, probado en el Xiaomi (Android 15).

## 10. Preguntas abiertas para el usuario

1. ✅ RESUELTO — Arquitectura: acceso directo a Supabase, sin login (RLS + publishable key).
2. Las **4 decisiones** de categorías (`mapa-categorias.md` §8) — se necesitan para F4.
3. Nombre e icono definitivos de la app (para F8).
4. ¿Aplicamos el **fix de enriquecimiento** en el backend antes de F5? (plan ya escrito).
