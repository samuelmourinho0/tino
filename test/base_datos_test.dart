import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/resumen_periodo.dart';
import 'package:tino/data/repositories/movimientos_repository.dart';

void main() {
  late AppDatabase db;
  late MovimientosRepository repo;

  // Cada test usa una base de datos nueva en memoria: rápida y aislada.
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MovimientosRepository(db);
  });
  tearDown(() => db.close());

  test('crea las cuentas y categorías por defecto', () async {
    final cuentas = await db.select(db.cuentas).get();
    expect(cuentas.map((c) => c.nombre), ['ABANCA', 'Revolut', 'Efectivo']);

    final categorias = await db.select(db.categorias).get();
    final gastos = categorias.where((c) => c.tipo == TipoCategoria.gasto);
    final ingresos = categorias.where((c) => c.tipo == TipoCategoria.ingreso);
    expect(gastos, hasLength(10));
    expect(ingresos.map((c) => c.nombre), [
      'Nómina',
      'Padres',
      'Otros ingresos',
    ]);
  });

  test(
    'filtra por rango y calcula el resumen sin contar transferencias',
    () async {
      final comida = await (db.select(
        db.categorias,
      )..where((c) => c.nombre.equals('Comida/Súper'))).getSingle();
      final nomina = await (db.select(
        db.categorias,
      )..where((c) => c.nombre.equals('Nómina'))).getSingle();

      Future<void> apuntar(
        TipoMovimiento tipo,
        int importe,
        DateTime fecha, {
        int? categoria,
        int? destino,
      }) => repo.insertar(
        MovimientosCompanion.insert(
          tipo: tipo,
          importe: importe,
          cuentaId: 1,
          categoriaId: Value(categoria),
          cuentaDestinoId: Value(destino),
          fecha: fecha,
        ),
      );

      await apuntar(
        TipoMovimiento.gasto,
        1250,
        DateTime(2026, 10, 5),
        categoria: comida.id,
      );
      await apuntar(
        TipoMovimiento.gasto,
        320,
        DateTime(2026, 10, 20),
        categoria: comida.id,
      );
      await apuntar(
        TipoMovimiento.ingreso,
        120000,
        DateTime(2026, 10, 1),
        categoria: nomina.id,
      );
      await apuntar(
        TipoMovimiento.transferencia,
        5000,
        DateTime(2026, 10, 2),
        destino: 2,
      );
      await apuntar(
        TipoMovimiento.gasto,
        999,
        DateTime(2026, 11, 1),
        categoria: comida.id,
      );

      final octubre = await repo
          .observarEnRango(desde: DateTime(2026, 10), hasta: DateTime(2026, 11))
          .first;
      expect(octubre, hasLength(4));
      // Ordenados del más reciente al más antiguo.
      expect(octubre.first.movimiento.fecha, DateTime(2026, 10, 20));
      // El JOIN trae la cuenta destino de la transferencia.
      final transferencia = octubre.firstWhere(
        (m) => m.tipo == TipoMovimiento.transferencia,
      );
      expect(transferencia.cuentaDestino?.nombre, 'Revolut');
      expect(transferencia.categoria, isNull);

      final resumen = ResumenPeriodo.calcular(octubre);
      expect(resumen.gastos, 1570);
      expect(resumen.ingresos, 120000);
      expect(resumen.saldo, 120000 - 1570);
      expect(resumen.gastoPorCategoria, {comida.id: 1570});

      // Filtrar por Revolut solo deja la transferencia (llega a Revolut).
      final revolut = await repo
          .observarEnRango(
            desde: DateTime(2026, 10),
            hasta: DateTime(2026, 11),
            cuentaId: 2,
          )
          .first;
      expect(revolut, hasLength(1));
    },
  );

  test('no permite importes de 0 o negativos', () async {
    expect(
      () => repo.insertar(
        MovimientosCompanion.insert(
          tipo: TipoMovimiento.gasto,
          importe: 0,
          cuentaId: 1,
          fecha: DateTime(2026, 10, 1),
        ),
      ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('las claves foráneas están activadas', () async {
    expect(
      () => repo.insertar(
        MovimientosCompanion.insert(
          tipo: TipoMovimiento.gasto,
          importe: 100,
          cuentaId: 999, // no existe
          fecha: DateTime(2026, 10, 1),
        ),
      ),
      throwsA(isA<SqliteException>()),
    );
  });
}
