/// Enumeraciones que se guardan en la base de datos.
///
/// drift las guarda como texto (`textEnum`) con el nombre del valor
/// ("gasto", "ingreso"…). Así podemos reordenarlas o añadir valores nuevos
/// sin estropear los datos ya guardados, cosa que sí pasaría si se guardaran
/// por su posición (`intEnum`).
library;

/// Tipo de un movimiento de dinero.
enum TipoMovimiento { gasto, ingreso, transferencia }

/// Tipo de una categoría: las de gasto y las de ingreso van por separado.
enum TipoCategoria { gasto, ingreso }

/// Cada cuánto se repite un movimiento recurrente.
enum Frecuencia { diaria, semanal, mensual, anual }
