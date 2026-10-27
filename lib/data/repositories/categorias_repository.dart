import 'package:drift/drift.dart';

import '../database/app_database.dart';

class CategoriasRepository {
  CategoriasRepository(this._db);

  final AppDatabase _db;

  /// Categorías no archivadas (de gasto y de ingreso), en su orden.
  Stream<List<Categoria>> observarActivas() {
    final consulta = _db.select(_db.categorias)
      ..where((c) => c.archivada.equals(false))
      ..orderBy([
        (c) => OrderingTerm(expression: c.tipo),
        (c) => OrderingTerm(expression: c.orden),
      ]);
    return consulta.watch();
  }

  Stream<List<Categoria>> observarArchivadas() {
    final consulta = _db.select(_db.categorias)
      ..where((c) => c.archivada.equals(true))
      ..orderBy([(c) => OrderingTerm(expression: c.nombre)]);
    return consulta.watch();
  }

  Future<Categoria?> obtener(int id) => (_db.select(
    _db.categorias,
  )..where((c) => c.id.equals(id))).getSingleOrNull();

  /// Crea la categoría al final de las de su tipo y devuelve su id.
  Future<int> crear(CategoriasCompanion categoria) async {
    final orden = await _siguienteOrden(categoria.tipo.value);
    return _db
        .into(_db.categorias)
        .insert(categoria.copyWith(orden: Value(orden)));
  }

  Future<void> guardar(Categoria categoria) =>
      _db.update(_db.categorias).replace(categoria);

  /// Igual que con las cuentas: archivar oculta, no borra. Los movimientos
  /// de una categoría archivada siguen contando en los totales.
  Future<void> archivar(Categoria categoria, {bool archivada = true}) async {
    await (_db.update(
      _db.categorias,
    )..where((c) => c.id.equals(categoria.id))).write(
      CategoriasCompanion(
        archivada: Value(archivada),
        orden: archivada
            ? const Value.absent()
            : Value(await _siguienteOrden(categoria.tipo)),
      ),
    );
  }

  Future<void> reordenar(List<int> idsEnOrden) => _db.transaction(() async {
    for (final (i, id) in idsEnOrden.indexed) {
      await (_db.update(_db.categorias)..where((c) => c.id.equals(id))).write(
        CategoriasCompanion(orden: Value(i)),
      );
    }
  });

  Future<int> _siguienteOrden(TipoCategoria tipo) async {
    final maximo = _db.categorias.orden.max();
    final consulta = _db.selectOnly(_db.categorias)
      ..addColumns([maximo])
      ..where(_db.categorias.tipo.equalsValue(tipo));
    final fila = await consulta.getSingle();
    return (fila.read(maximo) ?? -1) + 1;
  }
}
