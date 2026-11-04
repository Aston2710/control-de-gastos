# Incidente 2026-11-02: se borró el catálogo de categorías del teléfono

## Qué pasó
- Para instalar una versión nueva en el teléfono se usó `flutter install`. Ese comando
  **desinstala la app antes de instalarla**, y Android borra todos los datos locales de la app
  al desinstalar. Instalación nueva registrada: 2026-11-02 22:37 (hora de Venezuela).
- En el teléfono vivían, solo en `shared_preferences`:
  - el catálogo de categorías (`categorias_v1`): nombre, color, orden y "no contar en estadísticas";
  - la moneda predeterminada (`moneda_app`);
  - el corte de la bandeja "Por revisar" (`revision_desde`).
- Resultado: la app quedó sin categorías. Las transacciones **no perdieron** su categoría,
  porque cada una guarda el nombre en `transacciones.categoria` (Supabase).

## Recuperación
- Copia de seguridad de Google (`bmgr restore`): no sirvió, porque Google nunca había respaldado la app
  (`Skipping app with no doc url or kv pairs`).
- Se reconstruyó el catálogo con los **nombres reales** que hay en `transacciones.categoria`
  (14 categorías, 213 movimientos clasificados).
- **No se recuperaron**: los colores (se usaron los de la paleta), el orden (se ordenó por número
  de movimientos), las marcas de "no contar en estadísticas" (todas quedaron contando) ni las
  categorías que no tenían ningún movimiento.

## Cambios para que no se repita
1. **Prohibido `flutter install`** (regla en `CLAUDE.md`). Para instalar se usa
   `adb install -r`, que conserva los datos.
2. **Nada del usuario vive solo en el teléfono:**
   - Tabla nueva `categorias` en Supabase (migración `categorias_en_bd`, RLS `anon` igual que
     el ahorro). La app lee y escribe el catálogo ahí.
   - `configuracion.moneda_principal` guarda la moneda predeterminada (ya existía).
   - `configuracion.revision_desde` (columna nueva) guarda el corte de la bandeja.
   - Se retiró la dependencia `shared_preferences`.
3. Lo único que queda en el teléfono es la caché del worker de avisos (URL, clave pública y el
   último movimiento ya revisado). Se regenera sola al abrir la app.
