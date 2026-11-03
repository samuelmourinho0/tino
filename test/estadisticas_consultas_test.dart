import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/utils/fechas.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/estadisticas.dart';
import 'package:tino/data/repositories/categorias_repository.dart';
import 'package:tino/data/repositories/estadisticas_repository.dart';
import 'package:tino/data/repositories/movimientos_repository.dart';
import 'package:tino/data/repositories/recurrentes_repository.dart';

import 'ayudantes.dart';

void main() {
  late AppDatabase db;
  late EstadisticasRepository repo;
  late Map<String, int> cat;

  final octubre = DateTime(2026, 10);
  final noviembre = DateTime(2026, 11);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = EstadisticasRepository(db);
    cat = {
      for (final c in await db.select(db.categorias).get()) c.nombre: c.id,
    };
  });
  tearDown(() => db.close());

  Future<Totales> totales({int? cuentaId}) => repo
      .observarTotales(desde: octubre, hasta: noviembre, cuentaId: cuentaId)
      .first;

  test('transferencias: sin filtro no cuentan; con una cuenta, entran o '
      'salen', () async {
    final dia = DateTime(2026, 10, 10, 12);
    await apuntar(
      db,
      TipoMovimiento.gasto,
      1000,
      categoriaId: cat['Ocio'],
      fecha: dia,
    );
    await apuntar(
      db,
      TipoMovimiento.ingreso,
      5000,
      categoriaId: cat['Nómina'],
      fecha: dia,
    );
    await apuntar(
      db,
      TipoMovimiento.transferencia,
      2000,
      destinoId: 2,
      fecha: dia,
    );
    await apuntar(
      db,
      TipoMovimiento.gasto,
      300,
      cuentaId: 2,
      categoriaId: cat['Ocio'],
      fecha: dia,
    );
    // Fuera del mes: no cuenta.
    await apuntar(
      db,
      TipoMovimiento.gasto,
      9999,
      categoriaId: cat['Ocio'],
      fecha: noviembre,
    );

    // Todas las cuentas: la transferencia se anula (sale de una y entra en
    // otra).
    expect(await totales(), const Totales(gastos: 1300, ingresos: 5000));
    // Antes (fase 5) ABANCA daba gastos 1000 y Revolut ingresos 0: ahora
    // la transferencia sale de ABANCA (gasto) y llega a Revolut (ingreso).
    final abanca = await totales(cuentaId: 1);
    expect(
      abanca,
      const Totales(
        gastos: 3000,
        ingresos: 5000,
        transferenciasSalientes: 2000,
      ),
    );
    expect(abanca.gastosSinTransferencias, 1000);
    expect(
      await totales(cuentaId: 2),
      const Totales(gastos: 300, ingresos: 2000, transferenciasEntrantes: 2000),
    );

    final categorias = await repo
        .observarGastoPorCategoria(
          desde: octubre,
          hasta: noviembre,
          cuentaId: 2,
        )
        .first;
    // El gasto por categoría nunca lleva transferencias.
    expect(categorias.single.categoria.nombre, 'Ocio');
    expect(categorias.single.centimos, 300);
  });

  test(
    'las categorías archivadas siguen apareciendo, de mayor a menor',
    () async {
      final dia = DateTime(2026, 10, 3);
      await apuntar(
        db,
        TipoMovimiento.gasto,
        4500,
        categoriaId: cat['Regalos'],
        fecha: dia,
      );
      await apuntar(
        db,
        TipoMovimiento.gasto,
        1200,
        categoriaId: cat['Comida/Súper'],
        fecha: dia,
      );
      await apuntar(
        db,
        TipoMovimiento.gasto,
        800,
        categoriaId: cat['Comida/Súper'],
        fecha: dia,
      );
      final regalos = (await CategoriasRepository(db)
          .obtener(cat['Regalos']!))!;
      await CategoriasRepository(db).archivar(regalos);

      final lista = await repo
          .observarGastoPorCategoria(desde: octubre, hasta: noviembre)
          .first;
      expect(lista.map((g) => (g.categoria.nombre, g.centimos)), [
        ('Regalos', 4500),
        ('Comida/Súper', 2000),
      ]);
      expect(lista.first.categoria.archivada, isTrue);
    },
  );

  test('los recurrentes saltados y los futuros no cuentan', () async {
    final recurrentes = RecurrentesRepository(db);
    await recurrentes.crear(
      RecurrentesCompanion.insert(
        tipo: TipoMovimiento.gasto,
        importe: 1099,
        cuentaId: 1,
        categoriaId: Value(cat['Suscripciones']),
        frecuencia: Frecuencia.semanal,
        fechaInicio: DateTime(2026, 10, 5),
        proximaFecha: DateTime(2026, 10, 5),
      ),
    );
    // Hoy es 20 de octubre: se apuntan el 5, el 12 y el 19.
    final ids = await recurrentes.generarPendientes(
      ahora: DateTime(2026, 10, 20),
    );
    expect(ids, hasLength(3));
    expect((await totales()).gastos, 3297);

    // Saltar el del 12 (lo borra): ya no cuenta. El del 26 aún no existe.
    final saltado = (await MovimientosRepository(db).obtener(ids[1]))!;
    await MovimientosRepository(db).borrar(saltado.id);
    expect((await totales()).gastos, 2198);
  });

  test('por mes y por día en hora local (medianoche entre meses)', () async {
    // 31 oct a las 23:30 y 1 nov a las 00:30: meses distintos.
    await apuntar(
      db,
      TipoMovimiento.gasto,
      100,
      categoriaId: cat['Ocio'],
      fecha: DateTime(2026, 10, 31, 23, 30),
    );
    await apuntar(
      db,
      TipoMovimiento.gasto,
      200,
      categoriaId: cat['Ocio'],
      fecha: DateTime(2026, 11, 1, 0, 30),
    );
    await apuntar(
      db,
      TipoMovimiento.ingreso,
      5000,
      categoriaId: cat['Padres'],
      fecha: DateTime(2026, 11, 1, 9),
    );
    // El día del cambio de hora (25 oct).
    await apuntar(
      db,
      TipoMovimiento.gasto,
      50,
      categoriaId: cat['Ocio'],
      fecha: DateTime(2026, 10, 25, 23),
    );

    final porMes = await repo
        .observarPorMes(desde: DateTime(2025, 12), hasta: DateTime(2026, 12))
        .first;
    expect(porMes, {
      DateTime(2026, 10): const Totales(gastos: 150),
      DateTime(2026, 11): const Totales(gastos: 200, ingresos: 5000),
    });

    final porDia = await repo
        .observarGastoPorDia(desde: octubre, hasta: DateTime(2026, 11, 2))
        .first;
    expect(porDia, {
      DateTime(2026, 10, 25): 50,
      DateTime(2026, 10, 31): 100,
      DateTime(2026, 11, 1): 200,
    });
  });

  test(
    'primer movimiento (con y sin filtro) y actualización en vivo',
    () async {
      expect(await repo.observarPrimerMovimiento().first, isNull);
      await apuntar(
        db,
        TipoMovimiento.transferencia,
        100,
        destinoId: 2,
        fecha: DateTime(2026, 10, 20, 18),
      );
      await apuntar(
        db,
        TipoMovimiento.gasto,
        100,
        cuentaId: 3,
        categoriaId: cat['Ocio'],
        fecha: DateTime(2026, 10, 27),
      );
      expect(
        soloDia((await repo.observarPrimerMovimiento().first)!),
        DateTime(2026, 10, 20),
      );
      // Revolut recibió la transferencia: cuenta como su primer movimiento.
      expect(
        soloDia((await repo.observarPrimerMovimiento(cuentaId: 2).first)!),
        DateTime(2026, 10, 20),
      );
      expect(
        soloDia((await repo.observarPrimerMovimiento(cuentaId: 3).first)!),
        DateTime(2026, 10, 27),
      );

      // Al apuntar un gasto, el Stream emite los totales nuevos solo.
      final emitidos = <int>[];
      final suscripcion = repo
          .observarTotales(desde: octubre, hasta: noviembre)
          .listen((t) => emitidos.add(t.gastos));
      await pumpEventQueue();
      await apuntar(
        db,
        TipoMovimiento.gasto,
        700,
        categoriaId: cat['Ocio'],
        fecha: DateTime(2026, 10, 28),
      );
      await pumpEventQueue();
      await suscripcion.cancel();
      expect(emitidos, [100, 800]);
    },
  );
}
