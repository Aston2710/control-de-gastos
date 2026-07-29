# Persistencia local y modo sin conexión

> **Estado: analizado, NO implementado.** Documento de trabajo para retomar más adelante.
> Análisis hecho el 28-jul-2026 sobre el estado del repo en el commit `f2aedf0`.

## 1. El problema

La app necesita mostrar los datos aunque no haya internet. Cita del usuario:

> "en ocasiones puedo encontrarme en momentos donde no tengo internet, y quiero tener
> una vista (así sea medio desactualizada) de cómo voy, entonces, pienso en una
> persistencia en local para poder tener los datos a la mano y cargarlos al instante,
> y cuando tenga internet, se hace la consulta a Supabase para revisar los datos y
> refrescar."

Dos requisitos, y el segundo es tan importante como el primero:

1. **Ver los datos sin conexión**, aunque estén algo desactualizados.
2. **Carga instantánea**: pintar de inmediato desde local, sin esperar la red.

## 2. Qué pasa hoy sin internet (diagnóstico)

Camino actual del error:

```
SocketException → mapearErrorSupabase() → SinConexion → EstadoError (pantalla completa)
```

`lib/core/supabase/supabase_providers.dart` ya clasifica bien los errores y
`lib/core/widgets/estado_error.dart` los muestra con reintento. El problema no es el
manejo de errores: es que **no hay nada que mostrar**. Sin conexión no se ve ni el
saldo, ni el ahorro total, ni un movimiento.

**Ya sobrevive sin conexión** (porque ya es local):

| Dato | Dónde |
|---|---|
| Catálogo de categorías | `CategoriaLocalDatasource` → `shared_preferences`, clave `categorias_v1` |
| Moneda predeterminada | `shared_preferences`, clave `moneda_app` |

**Se pierde sin conexión** — exactamente tres fuentes:

| Dato | Provider |
|---|---|
| `transacciones` | `todasLasTransaccionesProvider`, `transaccionesDelMesProvider` |
| `configuracion` | `configuracionProvider` |
| Tasas BCV | `tasasActualesProvider` (red a `ve.dolarapi.com`) |

### ⚠️ Riesgo a verificar ANTES de construir nada

`lib/main.dart` hace `await Supabase.initialize(...)` **antes** de `runApp()`. Si esa
llamada falla o se cuelga sin red, la app no arranca y ningún caché sirve de nada.

En teoría `initialize` no hace red (configura el cliente y restaura la sesión local),
pero **hay que probarlo en modo avión** antes de invertir en lo demás. Si resulta que
bloquea, hay que envolverlo en `try/catch` con timeout.

## 3. El tamaño real decide la tecnología

Medición sobre la base de datos real (28-jul-2026):

| Métrica | Valor |
|---|---|
| JSON de todas las transacciones | **79 kB** |
| Bytes por fila | 670 |
| Filas | 121 |
| Ritmo de crecimiento | ~50 filas/mes ≈ **33 kB/año** |
| Proyección a 10 años | ~400 kB |

**Conclusión: no hace falta una base de datos local.** `sqflite`, `hive`, `isar` y
`drift` son desproporcionados a esta escala, y cada uno es una dependencia nueva con
código nativo (regla #5 de `CLAUDE.md`). Un snapshot JSON basta y sobra.

Además el patrón ya existe en el proyecto: `CategoriaLocalDatasource` es exactamente
el molde a replicar.

### Dónde guardar el snapshot

| Opción | Dependencia | Nota |
|---|---|---|
| **`shared_preferences`** | Ya instalada | Funciona bien a esta escala. Carga todo a memoria de golpe; a partir de ~1 MB se vuelve descuidado (≈25 años al ritmo actual). |
| **Archivo + `path_provider`** | **Ya está en el árbol como transitiva** (v2.1.6, vía `supabase_flutter`) | Técnicamente más correcto para datos en bloque. Promoverla a directa no descarga ni compila nada nuevo. |

**Recomendación:** `shared_preferences` por consistencia con el patrón existente.
Migrar a archivo si algún día importa — la decisión es reversible en ~20 líneas.

## 4. Sobre "seguro": el análisis honesto

**La `publishable key` ya viaja en el APK** (decisión documentada y correcta en
`CLAUDE.md`). Sin login y con RLS que permite SELECT al rol `anon`, cualquiera que
extraiga el APK puede leer toda la base de Supabase.

**Por eso cifrar el caché local no mueve la aguja**: sería una cerradura en la ventana
con la puerta abierta. El caché no es el eslabón débil.

Lo que sí mejora la seguridad de verdad, ordenado por impacto/esfuerzo:

### 4.1 `android:allowBackup="false"` ← hacer ya, con o sin caché

`android/app/src/main/AndroidManifest.xml` **no declara** `allowBackup`, así que
Android asume `true`. Hoy las categorías y preferencias ya se respaldan a la nube de
Google sin que se haya decidido. Con caché se iría el historial financiero completo.

Una línea de XML. Mejor relación impacto/esfuerzo de toda la lista.

### 4.2 Bloqueo con huella al abrir

Protege el escenario realista: alguien con el teléfono desbloqueado en la mano.
Requiere `local_auth` (dependencia nueva de verdad).

### 4.3 Supabase Auth

La solución de fondo: políticas RLS atadas a `auth.uid()` y la clave del APK deja de
dar acceso. Cambio grande; `CLAUDE.md` ya lo tiene anotado como "si algún día se publica".

### 4.4 Cifrar el caché

Último, no primero. Se haría con `flutter_secure_storage` (ya instalado, hoy sin usar)
guardando una llave AES en el Keystore de Android, y el JSON cifrado con ella. Necesita
un paquete de cifrado adicional. Es teatro mientras exista 4.3.

## 5. Arquitectura: caché primero, red después

Patrón *stale-while-revalidate*:

```
Abrir la app
   │
   ├─► Leer caché  ──► pintar YA (instantáneo, sin spinner)
   │
   └─► Consultar Supabase en paralelo
          ├── éxito  ──► guardar caché + repintar + sellar la hora
          └── falla  ──► conservar lo que ya se ve + avisar "sin conexión"
```

### Dos invariantes que no se pueden romper

1. **Nunca reemplazar datos buenos por un error.** Si hay caché, el `EstadoError` a
   pantalla completa NO debe aparecer: se degrada a un aviso discreto arriba.
2. **Siempre decir de cuándo son los datos.** "Así sea medio desactualizada" solo
   funciona si se sabe *cuán* desactualizada. Guardar un `guardado_en` junto al
   snapshot y mostrarlo: *"Sin conexión · datos del 28 jul, 14:32"*.

### Notas de implementación

- En Riverpod 3, un `AsyncNotifier` por fuente que emite `AsyncData(caché)` de entrada
  y luego el resultado de red.
- Punto de enganche ya existente: `refrescarTransacciones(ref)` centraliza la
  invalidación tras editar.
- **Versionar la clave** (`transacciones_v1`), como ya hace `categorias_v1`, para que
  un cambio de esquema no rompa la app con un caché viejo.

## 6. Qué cachear

| Dato | Tamaño | Nota |
|---|---|---|
| `transacciones` (todas) | 79 kB | El grueso |
| `configuracion` (1 fila) | <1 kB | Saldo, presupuesto, meta, ahorro previo |
| Tasas BCV + su fecha | ~50 B | Ver ⚠️ abajo |
| Categorías | — | Ya es local ✅ |

Cachear **el historial completo**, no solo el mes: `dineroDisponibleProvider` y
`ahorroTotalProvider` se alimentan de `todasLasTransaccionesProvider`, así que ambos
empiezan a funcionar sin conexión "gratis".

### ⚠️ Las tasas cacheadas obligan a cambiar textos

Hoy hay textos que dicen literalmente *"a la tasa € BCV de **hoy**"*
(`_TarjetaDinero._mostrar` en `dashboard_screen.dart`) y la valorización del Ahorro
total se calcula con la tasa del día.

Si se cachea una tasa de hace tres días y se sigue diciendo "de hoy", **la app miente**
— y viola la regla #6 de `CLAUDE.md`. Al cachear tasas hay que cambiar esos textos a
*"a la tasa del 25 jul"*.

Nota: `TarjetaAhorroTotal` ya oculta la valorización cuando falta la tasa, en vez de
inventar números. Ese comportamiento se debe mantener.

## 7. El punto difícil: escribir sin conexión

Leer es sencillo. Escribir no, y la app **sí escribe**:

| Operación | Repositorio |
|---|---|
| `insertarManual` (INSERT) | `TransaccionRepository` |
| `actualizarEditables` (UPDATE categoría/concepto/nota/etiquetas) | `TransaccionRepository` |
| `reasignarCategoria` (UPDATE masivo, todo el historial) | `TransaccionRepository` |
| 4 métodos de `configuracion` (preferencias, meta, saldo, ahorro base) | `ConfiguracionRepository` |

### Opción A — Solo lectura sin conexión (recomendada para empezar)

Sin conexión se ve todo, pero los botones de editar y añadir quedan deshabilitados con
un aviso claro. Simple, imposible de corromper, y cubre el 100% de lo pedido.

### Opción B — Escritura con cola (outbox)

Bastante más trabajo: cola persistida, reintentos, orden, y sobre todo **conflictos**
(si el backend cambió la fila mientras se estaba sin conexión, ¿quién gana?).

**Un hallazgo a favor, para cuando llegue:** `email_id` tiene restricción **UNIQUE** en
la tabla, y `insertarManual` genera `manual-<microsegundos>`. Los INSERT son por tanto
**naturalmente idempotentes**: reintentar no puede duplicar el movimiento. Media
batalla ganada gratis.

**El caso peor es `reasignarCategoria`**, un UPDATE masivo sobre todo el historial.
Simularlo local y reconciliarlo después es genuinamente delicado.

## 8. Riesgos concretos

1. **`Supabase.initialize` sin red** — verificar en modo avión antes de construir nada
   encima (ver §2).
2. **Primer arranque sin conexión** = caché vacío. Sigue necesitando un estado vacío
   decente, distinto del de error.
3. **Caché inconsistente con las categorías.** Las categorías son locales y las
   transacciones vendrían del caché; si se renombra una categoría sin conexión, los
   nombres dejan de coincidir con los de las transacciones cacheadas.
4. **Reloj del dispositivo.** El `guardado_en` y el "datos de hace X" dependen de la
   hora local; si el usuario la cambia, la antigüedad mostrada miente.

## 9. Fases propuestas

Independientes entre sí y del resto del roadmap (A2 histórico, B arrastre del saldo).

| Fase | Alcance |
|---|---|
| **C1 — Caché de lectura** | Snapshot local de transacciones + configuración + tasas. Arranque instantáneo desde caché, indicador de antigüedad, degradación del error a aviso, `allowBackup="false"`, corrección de los textos "de hoy". Edición deshabilitada sin conexión. |
| **C2 — Bloqueo con huella** | Opcional, independiente. La mejora de seguridad real. Requiere `local_auth`. |
| **C3 — Cola de escritura** | Opcional, más adelante. Solo si en la práctica molesta no poder registrar un gasto sin señal. |

## 10. Decisiones pendientes del usuario

1. **¿Solo lectura (C1) o también escritura con cola (C3)?**
   Recomendación: C1 primero. 90% del valor con 20% del trabajo, y no cierra la puerta a C3.
2. **¿Cifrar el caché?**
   Recomendación: no, por §4. Pero es decisión del usuario.
3. **¿`shared_preferences` o promover `path_provider` a dependencia directa?**
   Recomendación: `shared_preferences`. Se pregunta por la regla #5 de `CLAUDE.md`.
4. **¿Bloqueo con huella (C2)?**
   Requiere `local_auth`, dependencia nueva.

**Acción sin costo y sin depender de nada de lo anterior:** poner
`android:allowBackup="false"` en el manifiesto (§4.1).
