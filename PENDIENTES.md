# Pendientes de TINO

Fallos y carencias encontrados durante las fases, para corregirlos al
terminar todas. Ninguno afecta a los datos guardados (esos se arreglan en
el momento).

Gravedad: **alta** (rompe algo que se usa a diario), **media** (molesta o
confunde), **baja** (caso raro o detalle).

---

## 1. La lista de movimientos no se puede filtrar por categoría

- **Descripción:** en Estadísticas, tocar una categoría del desglose
  debería abrir sus movimientos de ese periodo, pero la lista de
  movimientos solo tiene búsqueda y agrupación, no un filtro por categoría.
  Por ahora esas filas no hacen nada al tocarlas.
- **Cómo reproducirlo:** ☰ → Estadísticas → tocar una categoría en
  "Gastos por categoría": no pasa nada.
- **Archivos:** `lib/features/movimientos/movimientos_screen.dart`,
  `lib/core/router.dart` (ruta `/movimientos?categoriaId=`),
  `lib/features/estadisticas/widgets/bloque_resumen.dart` (`_FilaCategoria`).
- **Gravedad:** baja (falta de funcionalidad).

## 2. Los recurrentes no se apuntan si la app sigue abierta al cambiar de día

- **Descripción:** el generador se ejecuta al abrir la app y al volver a
  primer plano. Si la dejas abierta en pantalla de un día para otro, los
  recurrentes del día nuevo no se apuntan hasta que sales y vuelves.
- **Cómo reproducirlo:** crear un recurrente para mañana, dejar TINO en
  primer plano pasada la medianoche (o cambiar la hora del simulador): no
  aparece hasta salir a la pantalla de inicio y volver.
- **Archivo:** `lib/features/recurrentes/generador_recurrentes.dart`
  (faltaría un temporizador hasta la próxima medianoche).
- **Gravedad:** baja.

## 3. Recurrentes apuntados con la hoja de revisión abierta no se revisan

- **Descripción:** si mientras está abierta la hoja "Se han apuntado N
  recurrentes" se apuntan otros (al volver a primer plano justo al cambiar
  de día), al cerrarla `marcarRevisados()` borra también sus ids de la
  lista de pendientes y ya no se enseñan. Los movimientos sí quedan bien
  guardados; solo se pierde el aviso.
- **Cómo reproducirlo:** difícil a mano; haría falta abrir la hoja, pasar a
  segundo plano, cambiar el día y volver.
- **Archivos:** `lib/features/recurrentes/widgets/hoja_revision.dart`,
  `lib/data/repositories/recurrentes_repository.dart` (`marcarRevisados`
  debería quitar solo los ids que se enseñaron).
- **Gravedad:** baja.

## 4. "Deshacer" al borrar un presupuesto agrupado puede quitar categorías a otro

- **Descripción:** al borrar un presupuesto (p. ej., "Ropa + Otros") y
  pulsar "Deshacer", se vuelve a crear con sus categorías. Si en esos
  segundos alguna de ellas se había añadido a otro presupuesto, vuelve a
  este y el otro la pierde.
- **Cómo reproducirlo:** borrar "Ropa + Otros", crear enseguida otro
  presupuesto con "Ropa" y pulsar "Deshacer" en el primer aviso (si sigue
  visible).
- **Archivo:** `lib/features/presupuestos/editar_presupuesto_screen.dart`
  (`_borrar`).
- **Gravedad:** baja.

## 5. Mes → Semana → Mes puede llevar al mes anterior

- **Descripción:** Mes → Semana → Mes puede llevar al mes anterior cuando
  el mes empieza en viernes, sábado o domingo. Al pasar de mes a semana se
  elige la semana que contiene el día 1; si ese día cae en viernes, sábado
  o domingo, la mayor parte de esa semana es del mes anterior, y al volver
  a «Mes» se elige el mes que contiene la mitad de la semana.
- **Cómo reproducirlo:** ir a noviembre de 2026 (el 1 es domingo) → hoja
  de periodos → Semana (26 oct – 1 nov) → Mes: aparece «Octubre 2026». No
  pasa con el mes actual, porque entonces se usa el día de hoy.
- **Arreglo propuesto:** al pasar de mes a semana, elegir la semana que
  contiene el día 4 (su jueves siempre cae dentro del mes).
- **Archivo:** `lib/data/models/periodo.dart` (`Periodo.cambiarTipo`).
- **Gravedad:** baja.
