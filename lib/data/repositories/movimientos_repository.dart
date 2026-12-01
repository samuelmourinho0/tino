import 'package:drift/drift.dart';

import '../../core/utils/texto.dart';
import '../database/app_database.dart';
import '../models/movimiento_detalle.dart';

/// Acceso a los movimientos.
///
/// Los repositorios son la única parte de la app que conoce SQL/drift. Las
/// pantallas solo ven métodos con nombres claros (observarEnRango, insertar…).
class MovimientosRepository {
  MovimientosRepository(this._db);

  final AppDatabase _db;

  /// Movimientos entre [desde] (incluido) y [hasta] (excluido), del más
  /// reciente al más antiguo. Si [cuentaId] no es nulo, solo los de esa
  /// cuenta (como origen o como destino de una transferencia).
  ///
  /// Devuelve un Stream: cada vez que cambia la tabla, drift vuelve a
  /// ejecutar la consulta y emite la lista nueva. Por eso la pantalla
  /// principal se actualiza sola al guardar un gasto.
  Stream<List<MovimientoDetalle>> observarEnRango({
    DateTime? desde,
    DateTime? hasta,
    int? cuentaId,
  }) {
    final m = _db.movimientos;
    return _observar([
      if (desde != null) m.fecha.isBiggerOrEqualValue(desde),
      if (hasta != null) m.fecha.isSmallerThanValue(hasta),
      if (cuentaId != null)
        m.cuentaId.equals(cuentaId) | m.cuentaDestinoId.equals(cuentaId),
    ]);
  }

  /// Los movimientos con estos ids que sigan existiendo.
  Stream<List<MovimientoDetalle>> observarPorIds(Iterable<int> ids) =>
      _observar([_db.movimientos.id.isIn(ids)]);

  /// Movimientos con su cuenta, categoría y cuenta destino que cumplan
  /// todas las [condiciones].
  Stream<List<MovimientoDetalle>> _observar(
    List<Expression<bool>> condiciones,
  ) {
    final m = _db.movimientos;
    // La tabla de cuentas aparece dos veces (origen y destino), así que la
    // segunda necesita un alias.
    final destino = _db.alias(_db.cuentas, 'destino');

    final consulta = _db.select(m).join([
      innerJoin(_db.cuentas, _db.cuentas.id.equalsExp(m.cuentaId)),
      leftOuterJoin(_db.categorias, _db.categorias.id.equalsExp(m.categoriaId)),
      leftOuterJoin(destino, destino.id.equalsExp(m.cuentaDestinoId)),
    ]);
    if (condiciones.isNotEmpty) {
      consulta.where(condiciones.reduce((a, b) => a & b));
    }
    consulta.orderBy([OrderingTerm.desc(m.fecha), OrderingTerm.desc(m.id)]);

    return consulta.watch().map(
      (filas) => [
        for (final fila in filas)
          MovimientoDetalle(
            movimiento: fila.readTable(m),
            cuenta: fila.readTable(_db.cuentas),
            categoria: fila.readTableOrNull(_db.categorias),
            cuentaDestino: fila.readTableOrNull(destino),
          ),
      ],
    );
  }

  /// Inserta y devuelve el id nuevo.
  Future<int> insertar(MovimientosCompanion movimiento) =>
      _db.into(_db.movimientos).insert(movimiento);

  Future<Movimiento?> obtener(int id) => (_db.select(
    _db.movimientos,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Sustituye el movimiento con el mismo id por [movimiento].
  Future<void> actualizar(Movimiento movimiento) =>
      _db.update(_db.movimientos).replace(movimiento);

  Future<void> borrar(int id) =>
      (_db.delete(_db.movimientos)..where((t) => t.id.equals(id))).go();

  /// Vuelve a insertar un movimiento borrado, con su mismo id (para el
  /// botón "Deshacer").
  Future<void> restaurar(Movimiento movimiento) =>
      _db.into(_db.movimientos).insert(movimiento);

  /// Categoría que proponer para un gasto con esta [nota] (por ejemplo, el
  /// comercio de un aviso de Apple Pay): la del gasto más reciente con la
  /// misma nota, sin importar mayúsculas ni tildes. Null si no hay ninguno
  /// o si su categoría ya está archivada o no es de gasto.
  ///
  /// SQLite no sabe quitar tildes, así que la comparación se hace aquí:
  /// se leen los gastos con nota, del más reciente al más antiguo, y se
  /// para en el primero que coincide.
  Future<int?> categoriaSugeridaParaNota(String nota) async {
    final buscada = normalizarNota(nota);
    if (buscada.isEmpty) return null;
    final m = _db.movimientos;
    final c = _db.categorias;
    final consulta =
        _db.selectOnly(m).join([innerJoin(c, c.id.equalsExp(m.categoriaId))])
          ..addColumns([m.nota, c.id, c.archivada, c.tipo])
          ..where(
            m.tipo.equalsValue(TipoMovimiento.gasto) & m.nota.equals('').not(),
          )
          ..orderBy([OrderingTerm.desc(m.fecha), OrderingTerm.desc(m.id)]);
    for (final fila in await consulta.get()) {
      if (normalizarNota(fila.read(m.nota)!) != buscada) continue;
      final valida =
          fila.read(c.archivada) == false &&
          fila.readWithConverter(c.tipo) == TipoCategoria.gasto;
      return valida ? fila.read(c.id) : null;
    }
    return null;
  }
}
