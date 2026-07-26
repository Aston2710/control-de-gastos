# Mapa de implementación: Categorías definidas por el usuario

> Fecha: 2026-07-19
> App: `control_de_gastos` (Flutter / Android)
> Alcance: catálogo de categorías propio del usuario + asignación a transacciones

---

## 1. Contexto y objetivo

Hoy todas las transacciones llegan sin categoría (`categoria = "Sin categoría"` en las 74
filas). El campo `categoria` es **editable desde la app** (contrato: `PATCH /transacciones/{id}`
permite `categoria`, `nota`, `etiquetas`, `concepto`).

Lo que se quiere:
- El usuario **crea y gestiona sus propias categorías** dentro de la app (nombre + color).
- Al asignar una categoría a un pago, **solo puede elegir de las categorías existentes** — sin
  texto libre.
- Esas categorías alimentan el donut del Dashboard, la lista de categorías y el ranking de
  Estadísticas del diseño.

No se toca el backend. No se agregan tasas paralelas (el `$` es **BCV**, ya viene calculado en
`monto_usd`; la UI lo etiqueta como tal). El euro queda fuera de alcance.

---

## 2. Decisión de arquitectura

| Tema | Decisión | Por qué |
|---|---|---|
| Dónde vive el **catálogo** de categorías | **Local en el dispositivo** (persistencia local) | No hay tabla catálogo en Supabase y no se toca backend |
| Cómo se **asigna** a una transacción | Escribir el **nombre** de la categoría en `transacciones.categoria` vía `PATCH /transacciones/{id}` | Es el campo editable que ya expone el contrato |
| Fuente de verdad de "qué categoría tiene un pago" | El **string** guardado en el backend (`categoria`) | Persiste con la transacción, sobrevive reinstalación |
| Fuente de verdad del **conjunto seleccionable** + color | El **catálogo local** | Es lo que el usuario administra |

**Consecuencia clave:** el catálogo local aporta la lista y los colores; el backend guarda el
nombre elegido. Si algún día se quiere sincronizar entre dispositivos, eso sí requeriría backend
(queda como mejora futura, fuera de alcance).

---

## 3. Modelo de datos

### 3.1 Entidad `Categoria` (local)

```
Categoria {
  String  id        // uuid/slug local, estable, NO se muestra
  String  nombre    // ← esto es lo que se guarda en transacciones.categoria
  int     colorHex  // color para donut/chips (paleta del diseño)
  int     orden     // orden de despliegue
  bool    reservada // true solo para "Sin categoría" (no editable/borrable)
}
```

- Modelo inmutable con `freezed` + `json_serializable` (stack de `CLAUDE.md`).
- No incluimos límite por categoría **aquí**: eso requiere config/backend y va en otra fase.

### 3.2 Persistencia local

- Guardar la lista como **JSON** en `shared_preferences` (clave p. ej. `categorias_v1`).
- `shared_preferences` es dependencia **nueva** → ver §7 (aprobar antes de instalar).
- `flutter_secure_storage` NO se usa aquí (es solo para la API_KEY; las categorías no son
  sensibles).

### 3.3 Semilla inicial (primer arranque)

Sembrar las 6 categorías del diseño + la reservada, con los colores del prototipo:

| Nombre | Color |
|---|---|
| Comida | `#ea9c8d` |
| Transporte | `#6ec9d8` |
| Hogar | `#9eb8c4` |
| Ocio | `#b7a6e3` |
| Suscripciones | `#e3c98e` |
| Salud | `#8ed4b0` |
| Sin categoría *(reservada)* | `#5b6770` |

El usuario luego puede renombrar, recolorear, reordenar, crear y borrar (excepto la reservada).

---

## 4. Estructura de archivos (feature-first)

```
lib/features/categorias/
├── data/
│   ├── categoria_local_datasource.dart   // lee/escribe JSON en shared_preferences
│   └── categoria_repository_impl.dart
├── domain/
│   ├── categoria.dart                     // modelo freezed
│   └── categoria_repository.dart          // interfaz (getAll, upsert, delete, reorder)
└── presentation/
    ├── categorias_controller.dart         // Riverpod Notifier (estado del catálogo)
    ├── categorias_screen.dart             // pantalla de gestión (CRUD + reorder)
    └── widgets/
        ├── categoria_chip.dart            // pill con color + nombre
        ├── categoria_selector.dart        // grid de SOLO categorías existentes
        └── categoria_form_sheet.dart      // bottom sheet crear/editar (nombre + color)
```

Integración con la feature de transacciones (ya prevista en `CLAUDE.md`):
- `lib/features/transacciones/.../detalle_*` → usa `categoria_selector` y llama al PATCH.
- El provider de categorías se inyecta con Riverpod donde se pinten donut/lista/ranking.

---

## 5. Flujos de la app

### 5.1 Gestión de categorías (nueva pantalla, dentro de **Ajustes**)
- Lista reordenable de categorías (color + nombre).
- **Crear**: botón "+" → sheet con nombre + selector de color (paleta curada).
- **Editar**: tocar una → mismo sheet.
- **Eliminar**: swipe/botón (bloqueado para la reservada y ver regla §6).
- Persiste en `shared_preferences` en cada cambio.

### 5.2 Asignar categoría a una transacción (**Detalle** → Editar)
- Se muestra `categoria_selector` con **solo las categorías del catálogo** (más "Sin categoría").
- Al elegir → `PATCH /transacciones/{id}` con `{ "categoria": "<nombre>" }`.
- Estados: guardando / éxito (refresca detalle y dashboard) / error con reintento.
- Sin campo de texto libre en ninguna parte.

### 5.3 Consumo en analítica
- **Donut / lista (Dashboard)** y **ranking (Estadísticas)**: agrupar las transacciones del mes por
  su string `categoria`, y para cada grupo tomar color/orden del catálogo local. Coincide con
  `catList` / `SHARES` del prototipo, pero calculado con datos reales.
- Las transacciones cuyo `categoria` no exista en el catálogo (ver §6) se agrupan bajo
  "Sin categoría".

---

## 6. Casos borde y reglas

| Caso | Regla |
|---|---|
| **Categoría "Sin categoría"** | Reservada: no se puede renombrar ni borrar. Es el default. |
| **Renombrar** una categoría en uso | El backend guardó el nombre viejo en N transacciones → al renombrar, ofrecer **migrar** (re-`PATCH` de las transacciones del mes con el nombre viejo → nuevo). Decisión abierta §8. |
| **Eliminar** una categoría en uso | Bloquear el borrado si hay transacciones con ese nombre en el mes visible, u ofrecer reasignar a "Sin categoría". Decisión abierta §8. |
| **String huérfano** (categoría borrada / otro dispositivo) | La transacción conserva su string; la UI la muestra bajo "Sin categoría" o con su nombre en gris. |
| **Nombres duplicados** | Prohibir crear dos categorías con el mismo nombre (case-insensitive). |
| **Color repetido** | Permitido pero advertir (el donut se vuelve ambiguo). |

---

## 7. Dependencias a aprobar (regla: no agregar sin preguntar)

- **`shared_preferences`** — persistencia local del catálogo (JSON). Justificación: es la vía
  estándar y ligera para datos locales no sensibles; evita tocar backend.
- Prerrequisitos del stack base (aún NO instalados en `pubspec.yaml`): `flutter_riverpod`,
  `freezed` + `json_serializable` (`build_runner`), y `dio` para el PATCH. Estos ya están previstos
  en `CLAUDE.md`; esta feature los asume instalados.

> ⚠️ Nada se instala hasta tu visto bueno.

---

## 8. Decisiones abiertas (necesito tu respuesta)

1. **Al renombrar** una categoría, ¿migro automáticamente las transacciones del mes (re-PATCH) o
   dejo el string viejo como huérfano? (Recomiendo migrar el mes visible).
2. **Al eliminar** una categoría en uso: ¿bloquear, o reasignar esas transacciones a
   "Sin categoría"? (Recomiendo reasignar).
3. **Identidad visual**: ¿color + inicial del nombre (como el prototipo) o quieres también **ícono**
   por categoría? (Recomiendo color + inicial para calcar el diseño; ícono como mejora futura).
4. **Alcance de la asignación**: ¿el selector va solo en **Detalle**, o también en la pantalla
   **Añadir** del diseño? (Ojo: "Añadir manual" tiene el conflicto de no existir endpoint POST —
   pendiente aparte).

---

## 9. Fases de implementación (verificables)

| Fase | Entregable | Verificación |
|---|---|---|
| **1. Dominio + persistencia** | Modelo `Categoria`, repo, datasource `shared_preferences`, semilla inicial | `flutter test` del repo (crear/leer/borrar/seed); `flutter analyze` sin warnings |
| **2. Pantalla de gestión** | `categorias_screen` (CRUD + reorder) accesible desde Ajustes | Prueba manual en dispositivo: crear/editar/borrar/reordenar y que persista al reabrir |
| **3. Selector + asignación** | `categoria_selector` en Detalle → `PATCH categoria`, con estados loading/error | Manual: asignar categoría a un pago real y ver que persiste (recargar mes) |
| **4. Analítica** | Donut, lista y ranking consumiendo el catálogo + datos reales | Manual: categorizar varios pagos y ver el donut/ranking actualizarse |
| **5. Casos borde** | Reglas de renombrar/eliminar (según §8) | Manual: renombrar/eliminar categoría en uso y validar comportamiento |

Al cerrar cada fase: `flutter analyze` (cero warnings nuevos), y confirmación tuya antes de la
siguiente (regla de trabajo de `CLAUDE.md`).

---

## 10. Resumen

- Catálogo de categorías **local**, administrado por el usuario (crear/editar/borrar/reordenar).
- Asignación **solo por selección** de categorías existentes → se guarda el nombre en
  `transacciones.categoria` vía `PATCH`.
- Habilita donut, lista y ranking del diseño con datos reales, sin tocar el backend.
- Falta tu decisión en los 4 puntos de §8 y aprobar las dependencias de §7 antes de codificar.
