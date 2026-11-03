import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/repeticion.dart';

/// Comprueba que una base de datos de la versión 1 (la que ya tienes en el
/// iPhone) pasa a la versión 2 sin perder nada.
void main() {
  test('de la versión 1 a la 2 se conservan los datos', () async {
    final esquemaV1 = File('test/datos/esquema_v1.sql').readAsStringSync();
    final conexion = NativeDatabase.memory(
      // Antes de que drift la abra, se crea tal como era en la versión 1.
      setup: (sqlite) {
        for (final sentencia in esquemaV1.split(';\n')) {
          if (sentencia.trim().isNotEmpty) sqlite.execute(sentencia);
        }
        sqlite.execute('''
          INSERT INTO cuentas (id, nombre, icono, color) VALUES
            (1, 'ABANCA', 'banco', 1), (2, 'Revolut', 'tarjeta', 2);
          INSERT INTO categorias (id, nombre, icono, color, tipo) VALUES
            (1, 'Comida/Súper', 'carrito', 3, 'gasto');
          INSERT INTO recurrentes
            (id, tipo, importe, cuenta_id, categoria_id, frecuencia, proxima_fecha)
            VALUES (1, 'gasto', 999, 1, 1, 'mensual', 1793484000);
          INSERT INTO movimientos (id, tipo, importe, cuenta_id, categoria_id, fecha, recurrente_id)
            VALUES (12, 'gasto', 1250, 1, 1, 1792000000, 1),
                   (13, 'transferencia', 5000, 1, NULL, 1792000100, NULL);
          UPDATE movimientos SET cuenta_destino_id = 2 WHERE id = 13;
          INSERT INTO ajustes VALUES ('ultima_cuenta', '2');
          PRAGMA user_version = 1;
        ''');
      },
    );
    final db = AppDatabase(conexion);
    addTearDown(db.close);

    final movimientos = await db.select(db.movimientos).get();
    expect(movimientos.map((m) => m.id), [12, 13]);
    expect(movimientos.first.recurrenteId, 1);
    expect(movimientos.last.cuentaDestinoId, 2);

    final r = (await db.select(db.recurrentes).get()).single;
    expect(r.intervalo, 1);
    expect(r.fechaInicio, r.proximaFecha);
    expect(r.repeticion.texto, 'Cada mes');

    expect((await db.select(db.ajustes).get()).single.valor, '2');
    expect(await db.select(db.presupuestos).get(), isEmpty);
    // Las tablas nuevas funcionan.
    final p = await db
        .into(db.presupuestos)
        .insert(PresupuestosCompanion.insert(importe: 4000));
    await db
        .into(db.presupuestoCategorias)
        .insert(
          PresupuestoCategoriasCompanion.insert(
            categoriaId: const Value(1),
            presupuestoId: p,
          ),
        );
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 2);
  });
}
