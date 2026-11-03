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
    PresupuestoCategorias,
    TiposCambio,
    Ajustes,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Sin parámetros abre el archivo real del iPhone. En los tests se le pasa
  /// una base de datos en memoria.
  AppDatabase([QueryExecutor? conexion]) : super(conexion ?? _abrirArchivo());

  /// Súbelo cada vez que cambien las tablas y añade la migración abajo.
  ///
  /// - 1: fases 1 a 3.
  /// - 2: fase 4. Recurrentes con intervalo y fecha de inicio; presupuestos
  ///   que pueden agrupar varias categorías.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Solo se ejecuta la primera vez que se abre la app.
    onCreate: (migrator) async {
      await migrator.createAll();
      await insertarDatosIniciales(this);
    },
    // Se ejecuta al abrir una base de datos de una versión anterior (la
    // que ya tienes en el iPhone). Tiene que conservar todos los datos.
    onUpgrade: (migrator, desde, hasta) async {
      if (desde < 2) {
        // alterTable crea la tabla nueva, copia las filas y borra la vieja.
        // Las columnas nuevas se rellenan: el intervalo con su valor por
        // defecto (1) y la fecha de inicio con la próxima fecha.
        await migrator.alterTable(
          TableMigration(
            recurrentes,
            newColumns: [recurrentes.intervalo, recurrentes.fechaInicio],
            columnTransformer: {
              recurrentes.fechaInicio: recurrentes.proximaFecha,
            },
          ),
        );
        // En la versión 1 no había ninguna pantalla para crear
        // presupuestos, así que la tabla está vacía y se puede rehacer.
        await migrator.deleteTable('presupuestos');
        await migrator.createTable(presupuestos);
        await migrator.createTable(presupuestoCategorias);
      }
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
