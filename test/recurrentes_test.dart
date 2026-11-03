import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/repeticion.dart';
import 'package:tino/data/repositories/recurrentes_repository.dart';

void main() {
  late AppDatabase db;
  late RecurrentesRepository repo;
  late Map<String, int> categorias;
  late int ahorro;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = RecurrentesRepository(db);
    categorias = {
      for (final c in await db.select(db.categorias).get()) c.nombre: c.id,
    };
    ahorro = await db
        .into(db.cuentas)
        .insert(
          CuentasCompanion.insert(nombre: 'Ahorro', icono: 'hucha', color: 0),
        );
  });
  tearDown(() => db.close());

  Future<int> crear(
    TipoMovimiento tipo,
    int importe,
    DateTime desde, {
    String? categoria,
    int? destino,
    String nota = '',
    Frecuencia frecuencia = Frecuencia.mensual,
    DateTime? fin,
  }) => repo.crear(
    RecurrentesCompanion.insert(
      tipo: tipo,
      importe: importe,
      cuentaId: 1,
      cuentaDestinoId: Value(destino),
      categoriaId: Value(categoria == null ? null : categorias[categoria]),
      nota: Value(nota),
      frecuencia: frecuencia,
      fechaInicio: desde,
      proximaFecha: desde,
      fechaFin: Value(fin),
    ),
  );

  Future<List<Movimiento>> movimientos() => (db.select(
    db.movimientos,
  )..orderBy([(m) => OrderingTerm(expression: m.id)])).get();

  test('los ejemplos: nómina, padres, Spotify y ahorro tras cobrar', () async {
    // Se crean en un orden cualquiera: la transferencia, la primera.
    final transferencia = await crear(
      TipoMovimiento.transferencia,
      10000,
      DateTime(2026, 9, 28),
      destino: ahorro,
      nota: 'Ahorro',
    );
    await crear(
      TipoMovimiento.ingreso,
      50000,
      DateTime(2026, 9, 28),
      categoria: 'Nómina',
    );
    await crear(
      TipoMovimiento.ingreso,
      15000,
      DateTime(2026, 10, 1),
      categoria: 'Padres',
    );
    await crear(
      TipoMovimiento.gasto,
      1099,
      DateTime(2026, 10, 15),
      categoria: 'Suscripciones',
      nota: 'Spotify',
    );

    // La app no se abre desde el 27 de septiembre hasta el 28 de octubre.
    final ids = await repo.generarPendientes(ahora: DateTime(2026, 10, 28, 9));
    final m = await movimientos();
    expect(m.map((m) => m.id), ids);
    String resumen(Movimiento m) =>
        '${m.fecha.day}/${m.fecha.month} ${m.tipo.name} ${m.importe}';
    expect(m.map(resumen), [
      '28/9 ingreso 50000',
      '28/9 transferencia 10000', // justo después de cobrar
      '1/10 ingreso 15000',
      '15/10 gasto 1099',
      '28/10 ingreso 50000',
      '28/10 transferencia 10000',
    ]);
    expect(m[1].recurrenteId, transferencia);
    expect(m[1].cuentaDestinoId, ahorro);
    expect(m[3].nota, 'Spotify');

    // Las próximas fechas avanzan y no se duplica nada al volver a abrir.
    final r = await repo.obtener(transferencia);
    expect(r!.proximaFecha, DateTime(2026, 11, 28));
    expect(
      await repo.generarPendientes(ahora: DateTime(2026, 10, 28, 22)),
      isEmpty,
    );

    // Quedan apuntados para revisarlos.
    expect(await repo.observarPorRevisar().first, ids);
    await repo.marcarRevisados();
    expect(await repo.observarPorRevisar().first, isEmpty);
  });

  test('pausados, con fecha de fin y saltar la próxima', () async {
    final pausado = await crear(
      TipoMovimiento.gasto,
      500,
      DateTime(2026, 10, 1),
      categoria: 'Ocio',
    );
    await (db.update(db.recurrentes)..where((r) => r.id.equals(pausado))).write(
      const RecurrentesCompanion(activo: Value(false)),
    );
    final semanal = await crear(
      TipoMovimiento.gasto,
      300,
      DateTime(2026, 10, 5),
      categoria: 'Transporte',
      frecuencia: Frecuencia.semanal,
      fin: DateTime(2026, 10, 19),
    );

    final ids = await repo.generarPendientes(ahora: DateTime(2026, 11, 30));
    // 5, 12 y 19 de octubre; el 26 ya pasa de la fecha de fin.
    expect(ids, hasLength(3));
    final r = (await repo.obtener(semanal))!;
    expect(r.terminado, isTrue);

    // Saltar la próxima: el mensual del día 31 pasa al 30 de noviembre.
    final mensual = await crear(
      TipoMovimiento.gasto,
      100,
      DateTime(2026, 10, 31),
      categoria: 'Casa',
    );
    final m = (await repo.obtener(mensual))!;
    await repo.cambiarProximaFecha(
      mensual,
      m.repeticion.siguiente(m.proximaFecha, inicio: m.fechaInicio),
    );
    expect((await repo.obtener(mensual))!.proximaFecha, DateTime(2026, 11, 30));
    expect(
      await repo.generarPendientes(ahora: DateTime(2026, 11, 29)),
      isEmpty,
    );
  });

  test('apuntar y repetir: este es el primero, el recurrente sigue', () async {
    final id = await repo.apuntarYRepetir(
      MovimientosCompanion.insert(
        tipo: TipoMovimiento.gasto,
        importe: 1099,
        cuentaId: 2,
        categoriaId: Value(categorias['Suscripciones']),
        fecha: DateTime(2026, 10, 28, 18, 30),
        nota: const Value('Spotify'),
      ),
      const Repeticion(Frecuencia.mensual),
    );
    final m = (await movimientos()).single;
    expect(m.id, id);
    final r = (await repo.obtener(m.recurrenteId!))!;
    expect(r.fechaInicio, DateTime(2026, 10, 28));
    expect(r.proximaFecha, DateTime(2026, 11, 28));
    expect(r.cuentaId, 2);
    expect(
      await repo.generarPendientes(ahora: DateTime(2026, 10, 28)),
      isEmpty,
    );

    // Al borrar el recurrente, el movimiento se queda.
    await repo.borrar(r.id);
    expect((await movimientos()).single.recurrenteId, isNull);
  });
}
