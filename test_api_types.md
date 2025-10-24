# Tipos de Pokémon - API vs App

## Tipos corregidos en la aplicación:
- Colorless ✅
- Darkness ✅ 
- Dragon ✅
- Fairy ✅
- Fighting ✅
- Fire ✅
- Grass ✅
- Lightning ✅ (era Electric)
- Metal ✅ (era Steel)
- Psychic ✅
- Water ✅

## Correcciones aplicadas:

### 1. **Filtros por tipo** - CORREGIDO ✅
- Cambié la query de `types:(Fire OR Water)` a `types:"Fire" OR types:"Water"`
- Agregué comillas para búsqueda exacta de tipos
- Usé formato correcto de OR para múltiples tipos

### 2. **Timeout detalles de carta** - CORREGIDO ✅  
- Agregué parámetro `select` para reducir payload de API
- Solo descarga campos necesarios para detalles
- Reduce el tiempo de carga significativamente

### 3. **Búsqueda por nombre** - MEJORADO ✅
- Búsqueda inteligente: exacta para nombres largos, wildcard para cortos
- `name:"Pikachu V"` para búsquedas específicas
- `name:Pika*` para búsquedas parciales

## Para probar:
1. Abrir filtros y seleccionar "Fire" o "Water"
2. Buscar por nombre exacto como "Pikachu V"
3. Ir a detalles de cualquier carta (debería cargar más rápido)