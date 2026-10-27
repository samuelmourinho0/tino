import 'package:drift/drift.dart';

import '../database/app_database.dart';

class CuentasRepository {
  CuentasRepository(this._db);

  final AppDatabase _db;

  /// Cuentas no archivadas, en el orden elegido por el usuario.
  Stream<List<Cuenta>> observarActivas() {
    final consulta = _db.select(_db.cuentas)
      ..where((c) => c.archivada.equals(false))
      ..orderBy([(c) => OrderingTerm(expression: c.orden)]);
    return consulta.watch();
  }
}
