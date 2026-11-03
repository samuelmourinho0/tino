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

## Saldo con filtro de cuenta no cuenta las transferencias
- Qué pasa: con el filtro Revolut, una transferencia ABANCA → Revolut de 100 € sale en la lista, pero el «Saldo» de abajo (pantalla principal y Movimientos) sigue en 0,00 €, y la fila muestra 100,00 € sin signo.
- Qué quiero: con una cuenta filtrada, Saldo = ingresos − gastos + transferencias que entran − transferencias que salen en el periodo. Las filas de transferencia con signo: «+100,00 €» si entra en la cuenta filtrada, «−100,00 €» si sale. Ingresos y Gastos siguen sin contar transferencias. Con «Todas las cuentas» no cambia nada.
- Archivos probables: pantalla principal (saldo inferior), movimientos_screen.dart, consultas de saldo.
- Gravedad: media (no afecta a datos, pero confunde).