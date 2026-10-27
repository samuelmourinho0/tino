import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'datos_iniciales.dart';
import 'enums.dart';
import 'tablas.dart';

export 'enums.dart';

part 'app_database.g.dart';

/// Base de datos SQLite de TINO.
///
/// El orden de la lista importa: una tabla tiene que crearse después de las
/// tablas a las que referencia (Movimientos apunta a Recurrentes, etc.).
@DriftDatabase(
  tables: [
    Cuentas,
    Categorias,
    Recurrentes,
    Movimientos,
    Presupuestos,
    TiposCambio,
    Ajustes,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Sin parámetros abre el archivo real del iPhone. En los tests se le pasa
  /// una base de datos en memoria.
  AppDatabase([QueryExecutor? conexion]) : super(conexion ?? _abrirArchivo());

  /// Súbelo cada vez que cambien las tablas y añade la migración abajo.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Solo se ejecuta la primera vez que se abre la app.
    onCreate: (migrator) async {
      await migrator.createAll();
      await insertarDatosIniciales(this);
    },
    beforeOpen: (detalles) async {
      // SQLite no comprueba las claves foráneas si no se le pide.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Guarda la base de datos en Documentos/tino.sqlite y la abre en un
  /// isolate aparte para que las consultas no bloqueen la interfaz.
  static QueryExecutor _abrirArchivo() => driftDatabase(name: 'tino');
}
