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
}
