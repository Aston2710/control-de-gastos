# Filtros de Movimientos + Categorías "no contar" en estadísticas

> Fecha: 2026-07-23
> Proyecto: `control_de_gastos` (frontend Flutter)
> Documentos relacionados: `docs/master-plan.md` · `docs/mapa-categorias.md` · `CLAUDE.md`
> Estado: implementado y verificado (`flutter analyze` limpio, tests en verde). Pendiente de commit.

---

## 1. Contexto y objetivo

Dos necesidades sobre la app BankTrack:

1. **Más filtros en la pantalla de Movimientos.** Antes solo había 3 "pills" (Todo / Gastos /
   Entradas) aplicadas en memoria. Se agregan filtros por **tarjeta**, por **categoría**, por
   **rango de fechas** y un filtro para **ocultar lo que no cuenta** en estadísticas.

2. **Atributo "contar en estadísticas" por categoría.** Un interruptor sí/no en el formulario de
   categoría. Cuando está en **NO**, las transacciones de esa categoría **quedan fuera de todo
   cálculo y de toda vista** (saldo, inicio, donut, estadísticas), y **solo** aparecen como un
   registro más en el histórico de Movimientos, editable.

   **Motivo de negocio:** el usuario a veces usa su cuenta para guardar dinero de terceros (p. ej.
   su papá) y devolverlo poco a poco. Ese dinero entra y sale, pero no es suyo, y distorsiona sus
   estadísticas y su saldo si se cuenta.

Durante la implementación se detectó y corrigió además un **desfase en el saldo por comisiones no
descontadas** (§5).

---

## 2. Decisiones de negocio (reglas)

### 2.1 Categoría marcada como "no contar en estadísticas"
- Es un atributo **por categoría** (no por transacción). Hoy la única así definida es la de papá
  (`cuenta papa`).
- Una transacción se considera excluida si su `categoria` coincide **exactamente** (por nombre)
  con una categoría local cuyo flag `contarEnEstadisticas == false`.
- **Efecto: fuera de TODO.** No afecta ni aparece en:
  - Dinero disponible (saldo)
  - Balance del mes / Entradas / Salidas
  - Presupuesto (gasto del mes)
  - Gasto por semana (barras)
  - Donut y lista de categorías
  - Lista "Recientes" del inicio
  - (Futuro) pantalla de Estadísticas
- **Único lugar donde SÍ aparece:** el histórico de **Movimientos**, como un registro normal y
  **editable**.
- Aplica a **ambos lados**: tanto entradas como salidas de esa categoría se excluyen.
- Las transacciones **sin categoría** siempre cuentan.
- Retrocompatibilidad: las categorías existentes nacen con el flag en **`true`** (contar). Excluir
  una es una acción manual del usuario.

### 2.2 Dinero disponible (saldo)
- El saldo **no se almacena**; se **recalcula** cada vez:
  `disponible = saldo_base + Σ(entradas) − Σ(salidas) − Σ(comisiones)` considerando **solo** los
  movimientos con fecha **posterior** a `saldo_fecha`.
- `saldo_base` y `saldo_fecha` los fija el usuario manualmente desde la app (tabla `configuracion`
  en Supabase). Todo lo anterior a `saldo_fecha` se asume ya incluido en el saldo base.
- La **comisión siempre se resta** (es dinero que salió de la cuenta), en cualquier tipo de
  movimiento, **incluidos los `rechazado`** (donde el monto no sale pero la comisión de Bs. 2 sí se
  cobró). Ver §5.
- Las categorías "no contar" **no afectan el saldo** (ni su monto ni su comisión).
- No hay actualización en tiempo real (no hay suscripción realtime a Supabase). El saldo se refresca
  cuando la app vuelve a leer las transacciones (al abrir, al hacer pull-to-refresh, o tras editar).

### 2.3 Filtros de Movimientos
- Se aplican **en memoria** sobre el historial completo (no en la query a Supabase).
- Dimensiones:
  - **Tipo**: Todo / Gastos / Entradas (acceso rápido con pills).
  - **Solo tarjeta**: `subtipo == 'tarjeta'`.
  - **Categoría**: una categoría específica del catálogo (o Todas).
  - **Ocultar "no cuenta"**: esconde las categorías excluidas de estadísticas.
  - **Rango de fechas**: inclusivo por día; con atajo "Este mes".
- Los filtros se combinan (AND). Las transacciones excluidas de estadísticas **siguen visibles** en
  Movimientos por defecto (solo se ocultan si se activa "Ocultar no cuenta").

---

## 3. Arquitectura relevante (recordatorio)

- **Categorías = catálogo local** en `shared_preferences` (`Categoria`: `id`, `nombre`, `colorHex`,
  `orden`, `contarEnEstadisticas`). En Supabase solo se guarda el **nombre** como texto en la
  columna `categoria` de cada transacción. La relación es **por nombre**, no por FK.
- **Estadísticas y saldo se calculan en el cliente** (Dart), no en la BD.
- Estado con **Riverpod**. Modelos con **freezed**. Gráficas con **fl_chart**.
- Sin cambios en Supabase ni en el backend por estas funcionalidades.

---

## 4. Implementación

### 4.1 Flag "Contar en estadísticas"

- **Modelo** — `lib/features/categorias/domain/categoria.dart`
  Nuevo campo `@Default(true) bool contarEnEstadisticas`. Regenerado con build_runner. El JSON viejo
  sin la clave carga como `true` (`json['contarEnEstadisticas'] as bool? ?? true`).

- **Notifier / providers** — `lib/features/categorias/presentation/categorias_providers.dart`
  - `crear(nombre, colorHex, {bool contarEnEstadisticas = true})`
  - `editar(id, {String? nombre, int? colorHex, bool? contarEnEstadisticas})`
  - Nuevo `categoriasExcluidasProvider` → `Set<String>` con los nombres de categorías cuyo flag está
    en `false`. Reutilizado por el dashboard y por los filtros.

- **Formulario** — `lib/features/categorias/presentation/widgets/categoria_form_sheet.dart`
  Interruptor `Switch.adaptive` "Contar en estadísticas" (primer Switch de la app), con subtítulo
  explicativo. Estado local `_contar`, se pasa a `crear`/`editar`.

- **Exclusión de cálculos** — `lib/features/dashboard/presentation/dashboard_providers.dart`
  - `cuentaEnEstadisticas(t, catalogo)`: `true` si la transacción no tiene categoría o su categoría
    no está apagada.
  - `calcularResumen(...)` filtra la lista una vez (`visibles`) y la usa para entradas, salidas,
    donut (`porCat`) y barras (`_gastoPorSemana`).
  - `dineroDisponibleProvider` / `calcularDisponible(...)` saltan las categorías excluidas.

- **Inicio (Recientes)** — `lib/features/dashboard/presentation/dashboard_screen.dart`
  La lista "Recientes" filtra las categorías excluidas (antes tomaba las del mes sin filtrar).

### 4.2 Filtros de Movimientos

- **Estado** — `lib/features/transacciones/presentation/transacciones_providers.dart`
  Clase inmutable `FiltrosMovimientos` (`tipo`, `soloTarjeta`, `categoria`, `ocultarNoCuenta`,
  `rango`) con `copyWith` (usa un centinela para distinguir "no cambiar" de "poner en null"), getter
  `hayAvanzados`, y `filtrosMovimientosProvider` (`StateProvider`). Se conserva el enum
  `FiltroMovimientos { todo, gastos, entradas }`.

- **Hoja de filtros** — `lib/features/transacciones/presentation/widgets/filtros_movimientos_sheet.dart` (nuevo)
  `showModalBottomSheet` con borrador local que solo se escribe al pulsar "Aplicar". Secciones:
  Tipo, Solo tarjeta (Switch), Ocultar "no cuenta" (Switch), Categoría (chips), Rango de fechas
  (`showDateRangePicker` + "Este mes"). Botones "Limpiar" y "Aplicar filtros".

- **Pantalla** — `lib/features/transacciones/presentation/movimientos_screen.dart`
  Barra con las pills de tipo + botón **"Filtros"** con punto indicador cuando `hayAvanzados`. La
  función `_aplicarFiltro(tx, filtros, excluidas)` encadena todas las dimensiones. Estado vacío y
  conteo adaptados a filtros activos.

---

## 5. Fix: comisiones no descontadas del saldo

**Problema detectado.** `monto_bs` y `comision_bs` son columnas separadas en Supabase. El saldo solo
restaba `monto_bs`, así que las comisiones nunca se descontaban → el saldo quedaba **por encima** del
real, y el desfase **crecía** con cada movimiento hasta el siguiente re-fijado manual del saldo.

**Conciliación real (corte 22-jul-2026 08:14, saldo base Bs. 44.947,53):**

| | Bs. |
|---|--:|
| Saldo que mostraba la app (solo monto) | 32.334,67 |
| Saldo real (monto + comisiones) | 32.294,83 |
| Desfase (de más) | 39,84 |

El desfase (Bs. 39,84) era exactamente la suma de comisiones de los 3 movimientos posteriores al
saldo base (37,84 de una transferencia + 2,00 de un envío).

**Solución.** Se extrajo la lógica a la función pura `calcularDisponible(base, desde, txs, excluidas)`
en `dashboard_providers.dart`, que resta **siempre** `comisionBs` de cada movimiento que cuenta, en
cualquier tipo (incluido `rechazado`), respetando la exclusión de categorías "no contar":

```dart
if (t.esEntrada)      total += t.montoBs;
else if (t.esSalida)  total -= t.montoBs;
total -= t.comisionBs ?? 0;   // siempre; incluye rechazados
```

**Supuesto:** las comisiones `exonerada` llegan con `comision_bs = 0`/null, así que `?? 0` las maneja
sin restar nada.

**Nota:** no se modificó el saldo en Supabase; el usuario lo re-fija desde la app. Con el nuevo
cálculo, el saldo mostrado se alinea con el banco automáticamente.

---

## 6. Archivos tocados

**Modificados**
- `lib/features/categorias/domain/categoria.dart` (+ regenerados `.freezed.dart` / `.g.dart`)
- `lib/features/categorias/presentation/categorias_providers.dart`
- `lib/features/categorias/presentation/widgets/categoria_form_sheet.dart`
- `lib/features/dashboard/presentation/dashboard_providers.dart`
- `lib/features/dashboard/presentation/dashboard_screen.dart`
- `lib/features/transacciones/presentation/transacciones_providers.dart`
- `lib/features/transacciones/presentation/movimientos_screen.dart`
- `test/resumen_test.dart` (nuevos casos)

**Creados**
- `lib/features/transacciones/presentation/widgets/filtros_movimientos_sheet.dart`

**Sin cambios:** Supabase / BD, backend, repositorios de datos. Sin dependencias nuevas.

---

## 7. Verificación

- `flutter analyze` → sin issues.
- `flutter test` → verde. Casos relevantes en `test/resumen_test.dart`:
  - `calcularResumen` excluye categorías "no contar" (entradas, salidas, balance, donut).
  - `calcularDisponible` resta montos y comisiones, incluidos los rechazados.
  - `calcularDisponible` ignora por completo las categorías "no contar" (ni monto ni comisión).

**Prueba manual en dispositivo (`ce5t9pu8uktst4be`):**
1. Ajustes → Categorías → editar `cuenta papa` y apagar "Contar en estadísticas".
2. Inicio (julio): la categoría no aparece en donut, ni en Recientes, ni afecta balance/saldo.
3. Movimientos: sus transacciones siguen apareciendo y son editables. Probar la hoja de "Filtros"
   (tarjeta, categoría, ocultar no-cuenta, rango de fechas) y el punto indicador.
4. Saldo: verificar que descuenta comisiones (incluido un rechazado si lo hay).

---

## 8. Pendientes / futuro

- **Refresco del saldo en el inicio:**
  - ✅ **Hecho (A):** el pull-to-refresh del Dashboard ahora invalida también
    `todasLasTransaccionesProvider` (fuente del saldo), así que al **deslizar para refrescar** en el
    inicio el saldo refleja los pagos nuevos del backend. Cambio en `dashboard_screen.dart` (onRefresh).
  - ⏳ **Pendiente (B) — actualización automática:** la navegación por
    `StatefulShellRoute.indexedStack` mantiene las pestañas vivas y los providers `autoDispose` no se
    reinician, y no hay suscripción realtime. Por eso el saldo se actualiza **al refrescar manualmente**,
    no solo cuando llega un pago. Opciones a decidir: invalidar por lifecycle (al reanudar / volver al
    inicio) o **suscripción Supabase Realtime**.
- **Pantalla de Estadísticas (Fase 6):** hoy es un placeholder. Cuando se construya, debe usar la misma
  lógica de exclusión (`calcularResumen` / `categoriasExcluidasProvider`).
- **Commit:** el repositorio git aún no está inicializado; los cambios de esta sesión quedan pendientes
  de commitear.
