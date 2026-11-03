import '../database/app_database.dart';

/// Claves de los ajustes guardados en la tabla Ajustes.
abstract final class ClavesAjustes {
  /// Última cuenta usada al apuntar, para proponerla la próxima vez.
  static const ultimaCuenta = 'ultima_cuenta';

  /// Límite de gasto de todo el mes, en céntimos. Sin él, no hay global.
  static const presupuestoGlobal = 'presupuesto_global';

  /// "1" si la pantalla principal está en modo presupuesto.
  static const modoPresupuesto = 'modo_presupuesto';

  /// Ids de los movimientos que los recurrentes han apuntado solos y que
  /// aún no has revisado, separados por comas ("12,13").
  static const recurrentesPorRevisar = 'recurrentes_por_revisar';
}

class AjustesRepository {
  AjustesRepository(this._db);

  final AppDatabase _db;

  /// El valor de [clave], y uno nuevo cada vez que cambie.
  ///
  /// `distinct` evita avisar a nadie si se guarda otro ajuste (drift
  /// vuelve a leer la tabla entera en cualquier cambio).
  Stream<String?> observar(String clave) {
    final consulta = _db.select(_db.ajustes)
      ..where((a) => a.clave.equals(clave));
    return consulta
        .watchSingleOrNull()
        .map((ajuste) => ajuste?.valor)
        .distinct();
  }

  Future<String?> obtener(String clave) async {
    final consulta = _db.select(_db.ajustes)
      ..where((a) => a.clave.equals(clave));
    return (await consulta.getSingleOrNull())?.valor;
  }

  /// Crea el ajuste o, si ya existe, cambia su valor.
  Future<void> guardar(String clave, String valor) => _db
      .into(_db.ajustes)
      .insertOnConflictUpdate(
        AjustesCompanion.insert(clave: clave, valor: valor),
      );

  Future<void> borrar(String clave) =>
      (_db.delete(_db.ajustes)..where((a) => a.clave.equals(clave))).go();
}
