import 'package:drift/drift.dart';

import 'enums.dart';

// Definición de todas las tablas de TINO.
//
// Con drift, cada clase que extiende `Table` es una tabla de SQLite y cada
// getter es una columna. `dart run build_runner build` genera a partir de
// aquí el código de acceso (app_database.g.dart): las clases de datos
// (Cuenta, Categoria…), los "companions" para insertar y las consultas.
//
// Reglas comunes:
// - Los importes son SIEMPRE céntimos enteros (12,50 € → 1250).
// - Los iconos se guardan como una clave de texto del catálogo
//   (core/constants/iconos.dart) y los colores como entero ARGB.

/// Cuentas donde está el dinero: ABANCA, Revolut, Efectivo…
@DataClassName('Cuenta')
class Cuentas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 40)();
  TextColumn get icono => text()();
  IntColumn get color => integer()();

  /// Dinero que había en la cuenta antes de empezar a usar TINO (céntimos).
  IntColumn get saldoInicial => integer().withDefault(const Constant(0))();

  /// Código ISO 4217 de la divisa (EUR, USD, GBP…).
  TextColumn get divisa =>
      text().withLength(min: 3, max: 3).withDefault(const Constant('EUR'))();

  /// Si cuenta para el saldo total (p. ej., una hucha que no quiero sumar).
  BoolColumn get incluidaEnTotal =>
      boolean().withDefault(const Constant(true))();

  /// Las cuentas archivadas no se borran (tienen movimientos) pero se ocultan.
  BoolColumn get archivada => boolean().withDefault(const Constant(false))();

  /// Posición en las listas (para poder reordenarlas).
  IntColumn get orden => integer().withDefault(const Constant(0))();
}

/// Categorías de gasto o de ingreso.
@DataClassName('Categoria')
class Categorias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 40)();
  TextColumn get icono => text()();
  IntColumn get color => integer()();
  TextColumn get tipo => textEnum<TipoCategoria>()();
  IntColumn get orden => integer().withDefault(const Constant(0))();
  BoolColumn get archivada => boolean().withDefault(const Constant(false))();
}

/// Plantillas de movimientos que se repiten (la nómina, Spotify, pasar
/// dinero a la hucha…).
///
/// Al abrir la app se apuntan los movimientos cuya [proximaFecha] ya haya
/// llegado y se avanza [proximaFecha] a la siguiente repetición.
@DataClassName('Recurrente')
class Recurrentes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tipo => textEnum<TipoMovimiento>()();
  // ignore: recursive_getters (drift analiza este código, no lo ejecuta)
  IntColumn get importe => integer().check(importe.isBiggerThanValue(0))();
  IntColumn get cuentaId => integer().references(Cuentas, #id)();
  @ReferenceName('recurrentesDestino')
  IntColumn get cuentaDestinoId =>
      integer().nullable().references(Cuentas, #id)();
  IntColumn get importeDestino => integer().nullable()();
  IntColumn get categoriaId =>
      integer().nullable().references(Categorias, #id)();
  TextColumn get nota => text().withDefault(const Constant(''))();

  /// Se repite cada [intervalo] días, semanas, meses o años.
  TextColumn get frecuencia => textEnum<Frecuencia>()();
  IntColumn get intervalo => integer()
      // ignore: recursive_getters (drift analiza este código, no lo ejecuta)
      .check(intervalo.isBiggerOrEqualValue(1))
      .withDefault(const Constant(1))();

  /// Primera repetición de la serie. En los mensuales y anuales su día es
  /// el que manda: si empieza un 31, en febrero se apunta el 28 y en marzo
  /// vuelve al 31.
  DateTimeColumn get fechaInicio => dateTime()();

  /// Siguiente repetición que falta por apuntar.
  DateTimeColumn get proximaFecha => dateTime()();

  /// Si se indica, la última repetición es como muy tarde este día.
  DateTimeColumn get fechaFin => dateTime().nullable()();

  /// false = pausado: no se apunta nada hasta que se reactive.
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get creadoEn => dateTime().withDefault(currentDateAndTime)();
}

/// Cada gasto, ingreso o transferencia apuntado.
///
/// El importe siempre es positivo: el signo lo da el [tipo].
@DataClassName('Movimiento')
@TableIndex(name: 'idx_movimientos_fecha', columns: {#fecha})
@TableIndex(name: 'idx_movimientos_cuenta', columns: {#cuentaId})
class Movimientos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tipo => textEnum<TipoMovimiento>()();
  // ignore: recursive_getters (drift analiza este código, no lo ejecuta)
  IntColumn get importe => integer().check(importe.isBiggerThanValue(0))();
  IntColumn get cuentaId => integer().references(Cuentas, #id)();

  /// Solo en transferencias: cuenta que recibe el dinero.
  @ReferenceName('movimientosDestino')
  IntColumn get cuentaDestinoId =>
      integer().nullable().references(Cuentas, #id)();

  /// Solo en transferencias entre cuentas de distinta divisa: lo que llega
  /// a la cuenta destino, en su divisa (fase 7).
  IntColumn get importeDestino => integer().nullable()();

  /// Nula en las transferencias, que no tienen categoría.
  IntColumn get categoriaId =>
      integer().nullable().references(Categorias, #id)();
  DateTimeColumn get fecha => dateTime()();
  TextColumn get nota => text().withDefault(const Constant(''))();

  /// Si lo generó un recurrente. Si se borra el recurrente, el movimiento
  /// se queda pero pierde el enlace (SET NULL).
  IntColumn get recurrenteId => integer().nullable().references(
    Recurrentes,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get creadoEn => dateTime().withDefault(currentDateAndTime)();
}

/// Límites de gasto mensuales por categoría.
///
/// Un presupuesto puede cubrir varias categorías a la vez ("Ropa + Otros":
/// 40 € entre las dos); cuáles son se guarda en [PresupuestoCategorias].
/// El presupuesto global (para todos los gastos) va en Ajustes.
@DataClassName('Presupuesto')
class Presupuestos extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Límite de cada mes (céntimos). Lo que sobra no pasa al siguiente.
  // ignore: recursive_getters (drift analiza este código, no lo ejecuta)
  IntColumn get importe => integer().check(importe.isBiggerThanValue(0))();
  IntColumn get orden => integer().withDefault(const Constant(0))();
}

/// Qué categorías entran en cada presupuesto.
///
/// La clave primaria es la categoría: así una categoría solo puede estar en
/// un presupuesto (si no, un mismo gasto contaría dos veces).
@DataClassName('PresupuestoCategoria')
class PresupuestoCategorias extends Table {
  IntColumn get categoriaId =>
      integer().references(Categorias, #id, onDelete: KeyAction.cascade)();
  IntColumn get presupuestoId =>
      integer().references(Presupuestos, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {categoriaId};
}

/// Tipos de cambio introducidos a mano (fase 7).
///
/// No es un importe sino una proporción, por eso aquí sí usamos un real:
/// el resultado de convertir se redondea a céntimos enteros.
@DataClassName('TipoCambio')
class TiposCambio extends Table {
  TextColumn get divisa => text().withLength(min: 3, max: 3)();

  /// Cuántos euros vale 1 unidad de [divisa] (1 USD → 0,92).
  RealColumn get eurosPorUnidad => real()();
  DateTimeColumn get actualizadoEn =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {divisa};
}

/// Ajustes de la app en formato clave → valor.
///
/// Van en la base de datos (y no en otro sitio) para que entren en las
/// copias de seguridad.
@DataClassName('Ajuste')
class Ajustes extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column> get primaryKey => {clave};
}
