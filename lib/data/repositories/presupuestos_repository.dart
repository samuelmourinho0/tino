import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../models/estado_presupuestos.dart';
import 'ajustes_repository.dart';

/// Presupuestos mensuales: el global (en Ajustes) y los de categoría.
class PresupuestosRepository {
  PresupuestosRepository(this._db) : _ajustes = AjustesRepository(_db);

  final AppDatabase _db;
  final AjustesRepository _ajustes;

  // --- Global ------------------------------------------------------------

  Stream<int?> observarGlobal() => _ajustes
      .observar(ClavesAjustes.presupuestoGlobal)
      .map((valor) => valor == null ? null : int.tryParse(valor));

  Future<int?> obtenerGlobal() async {
    final valor = await _ajustes.obtener(ClavesAjustes.presupuestoGlobal);
    return valor == null ? null : int.tryParse(valor);
  }

  /// Con null se quita el límite global.
  Future<void> guardarGlobal(int? importe) => importe == null
      ? _ajustes.borrar(ClavesAjustes.presupuestoGlobal)
      : _ajustes.guardar(ClavesAjustes.presupuestoGlobal, '$importe');

  // --- De categoría --------------------------------------------------------

  /// Presupuestos con sus categorías, en su orden.
  Stream<List<PresupuestoConCategorias>> observar() =>
      _consultaConCategorias().watch().map(_agrupar);

  Future<List<PresupuestoConCategorias>> obtenerTodos() async =>
      _agrupar(await _consultaConCategorias().get());

  JoinedSelectStatement<HasResultSet, dynamic> _consultaConCategorias() {
    final p = _db.presupuestos;
    final pc = _db.presupuestoCategorias;
    final c = _db.categorias;
    return _db.select(p).join([
      innerJoin(pc, pc.presupuestoId.equalsExp(p.id)),
      innerJoin(c, c.id.equalsExp(pc.categoriaId)),
    ])..orderBy([
      OrderingTerm(expression: p.orden),
      OrderingTerm(expression: p.id),
      OrderingTerm(expression: c.orden),
    ]);
  }

  /// Junta las filas (una por categoría) en un objeto por presupuesto.
  List<PresupuestoConCategorias> _agrupar(List<TypedResult> filas) {
    final porId = <int, (Presupuesto, List<Categoria>)>{};
    for (final fila in filas) {
      final presupuesto = fila.readTable(_db.presupuestos);
      porId
          .putIfAbsent(presupuesto.id, () => (presupuesto, []))
          .$2
          .add(fila.readTable(_db.categorias));
    }
    return [
      for (final (presupuesto, categorias) in porId.values)
        PresupuestoConCategorias(presupuesto, categorias),
    ];
  }

  /// Crea un presupuesto al final de la lista y devuelve su id.
  Future<int> crear(int importe, Set<int> categoriaIds) =>
      _db.transaction(() async {
        final maximo = _db.presupuestos.orden.max();
        final fila = await (_db.selectOnly(
          _db.presupuestos,
        )..addColumns([maximo])).getSingle();
        final id = await _db
            .into(_db.presupuestos)
            .insert(
              PresupuestosCompanion.insert(
                importe: importe,
                orden: Value((fila.read(maximo) ?? -1) + 1),
              ),
            );
        await _enlazar(id, categoriaIds);
        return id;
      });

  /// Cambia el límite y las categorías de un presupuesto.
  Future<void> guardar(int id, int importe, Set<int> categoriaIds) =>
      _db.transaction(() async {
        await (_db.update(_db.presupuestos)..where((p) => p.id.equals(id)))
            .write(PresupuestosCompanion(importe: Value(importe)));
        await (_db.delete(
          _db.presupuestoCategorias,
        )..where((pc) => pc.presupuestoId.equals(id))).go();
        await _enlazar(id, categoriaIds);
      });

  Future<void> _enlazar(int presupuestoId, Set<int> categoriaIds) async {
    for (final categoriaId in categoriaIds) {
      // insertOnConflictUpdate: si la categoría estaba en otro
      // presupuesto, pasa a este (nunca en dos a la vez).
      await _db
          .into(_db.presupuestoCategorias)
          .insertOnConflictUpdate(
            PresupuestoCategoriasCompanion.insert(
              categoriaId: Value(categoriaId),
              presupuestoId: presupuestoId,
            ),
          );
    }
    // Si al mover categorías algún presupuesto se ha quedado sin ninguna,
    // ya no sirve para nada.
    await _db.customStatement(
      'DELETE FROM presupuestos WHERE id NOT IN '
      '(SELECT presupuesto_id FROM presupuesto_categorias)',
    );
  }

  /// Borra el presupuesto (sus enlaces con categorías se borran solos por
  /// el ON DELETE CASCADE).
  Future<void> borrar(int id) =>
      (_db.delete(_db.presupuestos)..where((p) => p.id.equals(id))).go();

  // --- Gasto del mes -------------------------------------------------------

  /// Céntimos gastados entre [desde] y [hasta] por categoría, en TODAS las
  /// cuentas (el presupuesto es tuyo, no de una cuenta).
  Stream<Map<int, int>> observarGastoPorCategoria(
    DateTime desde,
    DateTime hasta,
  ) {
    final (consulta, leer) = _consultaGasto(desde, hasta);
    return consulta.watch().map(leer);
  }

  Future<Map<int, int>> gastoPorCategoria(
    DateTime desde,
    DateTime hasta,
  ) async {
    final (consulta, leer) = _consultaGasto(desde, hasta);
    return leer(await consulta.get());
  }

  /// SELECT categoria_id, SUM(importe) … GROUP BY categoria_id, escrito con
  /// la API de drift. Devuelve la consulta y cómo leer sus filas.
  (Selectable<TypedResult>, Map<int, int> Function(List<TypedResult>))
  _consultaGasto(DateTime desde, DateTime hasta) {
    final m = _db.movimientos;
    final total = m.importe.sum();
    final consulta = _db.selectOnly(m)
      ..addColumns([m.categoriaId, total])
      ..where(
        m.tipo.equalsValue(TipoMovimiento.gasto) &
            m.categoriaId.isNotNull() &
            m.fecha.isBiggerOrEqualValue(desde) &
            m.fecha.isSmallerThanValue(hasta),
      )
      ..groupBy([m.categoriaId]);
    Map<int, int> leer(List<TypedResult> filas) => {
      for (final fila in filas) fila.read(m.categoriaId)!: fila.read(total)!,
    };
    return (consulta, leer);
  }

  /// Resumen de los presupuestos del mes que contiene a [fecha], leído en
  /// el momento (para comparar antes y después de apuntar un gasto).
  Future<ResumenPresupuestos> resumenDelMes(DateTime fecha) async {
    final desde = DateTime(fecha.year, fecha.month);
    final hasta = DateTime(fecha.year, fecha.month + 1);
    return ResumenPresupuestos.calcular(
      limiteGlobal: await obtenerGlobal(),
      presupuestos: await obtenerTodos(),
      gastoPorCategoria: await gastoPorCategoria(desde, hasta),
    );
  }
}
