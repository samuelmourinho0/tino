import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/resumen_periodo.dart';
import 'package:tino/data/repositories/categorias_repository.dart';
import 'package:tino/data/repositories/cuentas_repository.dart';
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

  test('editar, borrar y restaurar (deshacer)', () async {
    final id = await repo.insertar(
      MovimientosCompanion.insert(
        tipo: TipoMovimiento.gasto,
        importe: 1000,
        cuentaId: 1,
        categoriaId: const Value(1),
        fecha: DateTime(2026, 10, 5),
        nota: const Value('Original'),
      ),
    );
    final original = (await repo.obtener(id))!;

    await repo.actualizar(original.copyWith(importe: 1500, nota: 'Editado'));
    expect((await repo.obtener(id))!.importe, 1500);

    await repo.borrar(id);
    expect(await repo.obtener(id), isNull);

    await repo.restaurar(original);
    final restaurado = (await repo.obtener(id))!;
    expect(restaurado.importe, 1000);
    expect(restaurado.nota, 'Original');
  });

  test('saldo de cada cuenta', () async {
    final cuentas = CuentasRepository(db);
    // ABANCA empieza con 100 €.
    await (db.update(db.cuentas)..where((c) => c.id.equals(1))).write(
      const CuentasCompanion(saldoInicial: Value(10000)),
    );
    Future<void> apuntar(TipoMovimiento tipo, int importe, {int? destino}) =>
        repo.insertar(
          MovimientosCompanion.insert(
            tipo: tipo,
            importe: importe,
            cuentaId: 1,
            cuentaDestinoId: Value(destino),
            categoriaId: Value(destino == null ? 1 : null),
            fecha: DateTime(2026, 10, 1),
          ),
        );
    await apuntar(TipoMovimiento.ingreso, 5000);
    await apuntar(TipoMovimiento.gasto, 2000);
    await apuntar(TipoMovimiento.transferencia, 3000, destino: 2);

    final saldos = await cuentas.observarSaldos().first;
    expect(saldos[1], 10000 + 5000 - 2000 - 3000);
    expect(saldos[2], 3000);
    expect(saldos[3], 0);
  });

  test('crear, reordenar y archivar cuentas', () async {
    final cuentas = CuentasRepository(db);
    final id = await cuentas.crear(
      CuentasCompanion.insert(nombre: 'Hucha', icono: 'hucha', color: 0),
    );
    // Se crea al final: después de ABANCA (0), Revolut (1) y Efectivo (2).
    expect((await cuentas.obtener(id))!.orden, 3);

    await cuentas.reordenar([id, 3, 1, 2]);
    final ordenadas = await cuentas.observarActivas().first;
    expect(ordenadas.map((c) => c.nombre), [
      'Hucha',
      'Efectivo',
      'ABANCA',
      'Revolut',
    ]);

    await cuentas.archivar(id);
    expect((await cuentas.observarActivas().first).length, 3);
    expect((await cuentas.observarArchivadas().first).single.nombre, 'Hucha');

    // Al recuperarla vuelve al final.
    await cuentas.archivar(id, archivada: false);
    expect((await cuentas.observarActivas().first).last.nombre, 'Hucha');
  });

  test('las categorías nuevas van al final de las de su tipo', () async {
    final categorias = CategoriasRepository(db);
    final gasto = await categorias.crear(
      CategoriasCompanion.insert(
        nombre: 'Gimnasio',
        icono: 'deporte',
        color: 0,
        tipo: TipoCategoria.gasto,
      ),
    );
    final ingreso = await categorias.crear(
      CategoriasCompanion.insert(
        nombre: 'Clases',
        icono: 'estudios',
        color: 0,
        tipo: TipoCategoria.ingreso,
      ),
    );
    expect((await categorias.obtener(gasto))!.orden, 10);
    expect((await categorias.obtener(ingreso))!.orden, 3);
  });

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
