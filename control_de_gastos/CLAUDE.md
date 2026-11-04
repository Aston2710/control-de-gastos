# BankTrack — App Móvil Flutter (Android)

## Qué es este proyecto
App Flutter (Android) para visualizar gastos y transacciones bancarias personales
(banco BVC, Venezuela). Esta app es SOLO el frontend y se conecta **directamente a
Supabase** (ver "Datos" abajo). El backend existe por separado y solo se encarga de
la INGESTA (leer correos → escribir en Supabase); no se comunica con la app. Nunca
modifiques, sugieras modificar, ni asumas cambios en el backend sin preguntar primero.

## Idioma
- Toda la UI en **español** (es-VE).
- Comentarios de código y nombres de variables en español o inglés consistente
  (preferir español para entidades de dominio: `Transaccion`, `Resumen`, `Cierre`).
- Comunícate conmigo en español.

## ⛔ Reglas que no se rompen (incidente 2026-11-02)
- **PROHIBIDO `flutter install`.** Desinstala la app antes de instalar y borra todos sus
  datos del teléfono. Así se perdió el catálogo de categorías el 2026-11-02
  (ver `docs/incidente-2026-11-02-categorias.md`). Para instalar:
  `flutter build apk --release --target-platform android-arm64` (solo arm64, el procesador
  del teléfono: compila en menos de la mitad del tiempo) y luego
  `adb -s ce5t9pu8uktst4be install -r build/app/outputs/flutter-apk/app-release.apk`.
  Para el Kotlin hace falta `JAVA_HOME="/c/Program Files/Android/Android Studio/jbr"`.
  Tampoco `adb uninstall` ni nada que desinstale o borre datos de la app.
- **Ningún dato del usuario se guarda solo en el teléfono.** Todo lo que el usuario crea o
  configura vive en Supabase (`categorias`, `configuracion`, ahorro…). Nada de
  `shared_preferences` ni archivos locales para datos o preferencias. Lo único local
  permitido es estado técnico desechable (p. ej. la caché del worker de avisos), que se
  puede regenerar sin pérdida.

## Entorno de desarrollo
- OS: Windows 11 Pro 64-bit, editor VS Code
- Flutter 3.41.4 stable en `C:\Users\redon\flutter\3.41.4`
- Dispositivo de pruebas: Xiaomi/Redmi, Android 15 (API 35), ID `ce5t9pu8uktst4be`
- Comandos de verificación: `flutter analyze`, `flutter test`. Para instalar, ver las reglas
  de arriba (nunca `flutter install`).

## Datos: acceso directo a Supabase (NO hay API backend)
La app usa el SDK `supabase_flutter` para leer/editar Supabase directamente, con la
**publishable/anon key** protegida por RLS. NO se usa la API REST de Railway.

Contexto de la decisión (2026-07-19): Railway solo da 30 días gratis y el backend no
está desplegado (corre local, no alcanzable desde el teléfono). Supabase es la nube
siempre disponible y ya tiene políticas RLS listas para el rol `anon`.

- Project URL: `https://nabmpdxjcivsqiygezxs.supabase.co`
- Publishable key (segura de incluir en el cliente, protegida por RLS):
  `sb_publishable_gCeg5jQjpIePWcngBnE__Q_MWiV_9BX`
  Va en `lib/core/supabase/supabase_config.dart`. **NUNCA** incluir la `service_role` key
  en la app (esa es solo del backend y da acceso total).
- El backend sigue existiendo pero SOLO para ingesta (escribe con `service_role`).
  App y backend no se comunican. NO TOCAR el backend.

### Qué puede hacer la app (según RLS del rol `anon`)
| Tabla | Operaciones permitidas |
|---|---|
| `transacciones` | SELECT, UPDATE, INSERT (solo movimientos manuales) |
| `categorias` | SELECT, INSERT, UPDATE, DELETE (catálogo del usuario) |
| `configuracion` | SELECT, UPDATE |
| `cierres_mensuales` | SELECT |
| `ahorro_bolsillos` | SELECT, INSERT, UPDATE, DELETE |
| `ahorro_movimientos` | SELECT, INSERT, UPDATE, DELETE |

- La app NO borra transacciones del banco (modelo solo-ingesta); solo inserta las
  que registra el usuario a mano (`email_id` con prefijo `manual-`).
- **El ahorro sí lo administra la app por completo.** `ahorro_bolsillos` (dónde está
  guardado: efectivo, Binance…) y `ahorro_movimientos` (aportes y retiros) son tablas
  propias del usuario, no de la ingesta. El saldo de un bolsillo NO se guarda: es la
  suma de sus movimientos, así no puede quedar desincronizado.
- El ahorro lleva su propia moneda (`usdt` por defecto, el dólar de Binance) y **no se
  convierte a Bs**: los saldos se muestran en su unidad. Monedas distintas no se suman
  entre sí.
- Lo que sale del banco hacia la categoría de ahorro es histórico (`Salió del banco`),
  NO el saldo: el banco no sabe dónde quedó el dinero ni se entera de los retiros.
- `resumen` y `estadisticas` NO son tablas: se calculan en el cliente a partir de las
  `transacciones` del mes.
- Aunque a nivel de BD el UPDATE de `transacciones` no restringe columnas, por disciplina
  la app SOLO modifica `categoria`, `concepto`, `nota`, `etiquetas`. El resto es de solo
  lectura (lo escribe el backend).
- Sin login por ahora (app personal de un solo usuario). Si algún día se publica, migrar a
  Supabase Auth con políticas atadas a `auth.uid()`.
- El esquema real de las tablas se consulta con las herramientas MCP de Supabase
  (`list_tables`) — no asumir columnas.

## Modelo de datos: Transaccion
Campos relevantes (tabla `transacciones` en Supabase):
- `id` (UUID), `fecha` (timestamptz), `mes_corte` (`2026-06`)
- `tipo`: `entrada` | `salida` | `rechazado` | `enriquecimiento`
- `subtipo`: `recibido` | `enviado` | `transferencia` | `rechazado` | `tarjeta` | `pago_inmediato` | `servicio`
- `monto_bs` (decimal, INMUTABLE), `tasa_dolar`, `monto_usd`
- `comision_bs`, `comision_fuente`: `calculada` | `declarada` | `exonerada`
- `referencia`, `celular_origen`, `contacto_destino`, `banco_destino`,
  `beneficiario`, `comercio`, `tarjeta_ultimos`
- Editables por el usuario: `concepto`, `categoria`, `nota`, `etiquetas` (lista)

Reglas de dominio:
- Montos siempre se muestran en doble moneda: Bs y USD (tasa BCV del momento
  de la transacción, ya viene calculada — no recalcular).
- Formato de moneda venezolano: `Bs. 1.234,56` (punto miles, coma decimal).
- Transacciones `rechazado`: el dinero NO salió, pero la comisión de Bs. 2 sí
  se cobró — la UI debe dejar esto claro.
- `entrada` en verde, `salida` en rojo/neutro, `rechazado` con indicador de
  advertencia.

## Arquitectura de la app
- Patrón: feature-first (`lib/features/<feature>/`) con capas
  `data / domain / presentation` por feature.
- Estado: Riverpod (`flutter_riverpod` + `riverpod_generator` si aplica).
- Datos: `supabase_flutter` (SDK oficial) para consultar/editar Supabase directo.
- Modelos inmutables con `freezed` + `json_serializable`.
- Navegación: `go_router`.
- Gráficas: `fl_chart`.
- Persistencia: **solo Supabase**. El catálogo de categorías está en la tabla `categorias`;
  la moneda (`moneda_principal`) y el corte de la bandeja (`revision_desde`) en `configuracion`.
- Manejo de errores: toda operación de datos debe distinguir mínimo: sin conexión /
  error de Supabase (`PostgrestException`) / respuesta vacía. Cada pantalla tiene estados:
  loading, error (con retry), vacío, y con datos.
- `dio` y `flutter_secure_storage` quedaron instalados de una fase previa pero NO se usan
  con el modelo Supabase directo (se pueden retirar más adelante).

## Reglas de trabajo (importante)
1. **Pregunta antes de asumir.** Si una decisión de UX, estructura JSON,
   librería o comportamiento no está clara, haz la pregunta y espera respuesta.
   Prefiero responder 5 preguntas que revisar código basado en suposiciones.
2. **Planifica antes de codificar.** Para cualquier tarea no trivial, presenta
   primero el plan (archivos a crear/modificar y por qué) y espera mi aprobación.
3. **Trabaja por fases pequeñas y verificables.** Al final de cada fase:
   ejecuta `flutter analyze` (cero warnings nuevos) y dime qué probar
   manualmente en el dispositivo antes de continuar.
4. **No avances a la siguiente fase sin mi confirmación explícita.**
5. **No agregues dependencias** fuera de las listadas sin justificarlo y
   preguntar primero.
6. **No generes datos falsos silenciosamente.** Si la API no responde, muéstralo
   como error; los mocks solo en tests.
7. Commits pequeños y descriptivos en español al cerrar cada fase
   (ej: `feat: dashboard con resumen mensual`).

## Diseño visual
El prototipo de referencia está en `design/` (capturas/código de Claude Design).
Replicar su estética: colores, espaciado, jerarquía. Si algo del prototipo
contradice una buena práctica de Flutter/Material 3, señálalo y propón
alternativa antes de implementar.