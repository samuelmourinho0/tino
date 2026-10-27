import '../database/app_database.dart';

/// Claves de los ajustes guardados en la tabla Ajustes.
abstract final class ClavesAjustes {
  /// Última cuenta usada al apuntar, para proponerla la próxima vez.
  static const ultimaCuenta = 'ultima_cuenta';
}

class AjustesRepository {
  AjustesRepository(this._db);

  final AppDatabase _db;

  Stream<String?> observar(String clave) {
    final consulta = _db.select(_db.ajustes)
      ..where((a) => a.clave.equals(clave));
    return consulta.watchSingleOrNull().map((ajuste) => ajuste?.valor);
  }

  /// Crea el ajuste o, si ya existe, cambia su valor.
  Future<void> guardar(String clave, String valor) => _db
      .into(_db.ajustes)
      .insertOnConflictUpdate(
        AjustesCompanion.insert(clave: clave, valor: valor),
      );
}
