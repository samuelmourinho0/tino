import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/estado_presupuestos.dart';
import 'package:tino/data/repositories/presupuestos_repository.dart';

import 'ayudantes.dart';

void main() {
  late AppDatabase db;
  late PresupuestosRepository repo;
  late Map<String, int> ids;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = PresupuestosRepository(db);
    final categorias = await db.select(db.categorias).get();
    ids = {for (final c in categorias) c.nombre: c.id};
  });
  tearDown(() => db.close());

  /// Los presupuestos de ejemplo: Comida/Súper 160 €, Ocio 160 €,
  /// Transporte 20 €, Suscripciones 20 € y Ropa + Otros 40 €.
  Future<void> crearEjemplos() async {
    await repo.crear(16000, {ids['Comida/Súper']!});
    await repo.crear(16000, {ids['Ocio']!});
    await repo.crear(2000, {ids['Transporte']!});
    await repo.crear(2000, {ids['Suscripciones']!});
    await repo.crear(4000, {ids['Ropa']!, ids['Otros']!});
  }

  test('niveles: bien, aviso desde el 80 % y superado al pasar el 100 %', () {
    EstadoPresupuesto e(int gastado) =>
        EstadoPresupuesto(nombre: 'Ocio', limite: 16000, gastado: gastado);
    expect(e(12799).nivel, NivelPresupuesto.bien);
    expect(e(12800).nivel, NivelPresupuesto.aviso); // justo el 80 %
    expect(e(16000).nivel, NivelPresupuesto.aviso); // justo el límite
    expect(e(16001).nivel, NivelPresupuesto.superado);
    expect(e(16001).restante, -1);
  });

  test('presupuesto agrupado y global con gastos reales', () async {
    await crearEjemplos();
    await repo.guardarGlobal(40000);

    final octubre = DateTime(2026, 10, 15);
    await apuntar(
      db,
      TipoMovimiento.gasto,
      2500,
      categoriaId: ids['Ropa'],
      fecha: octubre,
    );
    await apuntar(
      db,
      TipoMovimiento.gasto,
      1000,
      categoriaId: ids['Otros'],
      fecha: octubre,
    );
    await apuntar(
      db,
      TipoMovimiento.gasto,
      4200,
      categoriaId: ids['Comida/Súper'],
      fecha: octubre,
    );
    // Otro mes y una transferencia: no cuentan.
    await apuntar(
      db,
      TipoMovimiento.gasto,
      9999,
      categoriaId: ids['Ropa'],
      fecha: DateTime(2026, 9, 30, 23, 59),
    );
    await apuntar(
      db,
      TipoMovimiento.transferencia,
      5000,
      fecha: octubre,
      destinoId: 2,
    );

    final resumen = await repo.resumenDelMes(octubre);
    expect(resumen.categorias.map((e) => e.nombre), [
      'Comida/Súper',
      'Ocio',
      'Transporte',
      'Suscripciones',
      'Ropa + Otros',
    ]);
    final ropaOtros = resumen.porCategoria[ids['Otros']]!;
    expect(ropaOtros.gastado, 3500);
    expect(ropaOtros.restante, 500);
    expect(ropaOtros.nivel, NivelPresupuesto.aviso); // 87 %
    expect(resumen.global!.gastado, 7700);
    expect(resumen.global!.restante, 32300);
    expect(resumen.sumaCategorias, 40000);
    // Lo que sobra no pasa al mes siguiente: noviembre empieza de cero.
    final noviembre = await repo.resumenDelMes(DateTime(2026, 11, 1));
    expect(noviembre.global!.restante, 40000);
    expect(noviembre.porCategoria[ids['Ropa']]!.gastado, 0);
  });

  test('una categoría solo está en un presupuesto', () async {
    await repo.crear(16000, {ids['Ocio']!});
    final juntos = await repo.crear(5000, {ids['Ocio']!, ids['Regalos']!});
    // Ocio se mueve al nuevo y el primero, vacío, desaparece.
    final todos = await repo.obtenerTodos();
    expect(todos.map((p) => p.nombre), ['Ocio + Regalos']);
    expect(await db.select(db.presupuestos).get(), hasLength(1));
    // Al borrarlo se van también sus enlaces (ON DELETE CASCADE).
    await repo.borrar(juntos);
    expect(await db.select(db.presupuestoCategorias).get(), isEmpty);
  });

  test('avisos solo al cruzar un umbral', () async {
    await crearEjemplos();
    final dia = DateTime(2026, 10, 20);
    Future<ResumenPresupuestos> resumen() => repo.resumenDelMes(dia);
    final ocio = ids['Ocio']!;

    var antes = await resumen();
    await apuntar(
      db,
      TipoMovimiento.gasto,
      12000,
      categoriaId: ocio,
      fecha: dia,
    );
    var despues = await resumen();
    expect(
      AvisoPresupuesto.alApuntar(
        antes: antes,
        despues: despues,
        categoriaId: ocio,
      ),
      isNull,
    );

    antes = despues;
    await apuntar(
      db,
      TipoMovimiento.gasto,
      1600,
      categoriaId: ocio,
      fecha: dia,
    );
    despues = await resumen();
    final aviso = AvisoPresupuesto.alApuntar(
      antes: antes,
      despues: despues,
      categoriaId: ocio,
    )!;
    expect(aviso.nivel, NivelPresupuesto.aviso);
    expect(aviso.texto, 'Llevas el 85 % de Ocio: quedan 24,00\u00A0€');

    // Otro gasto pequeño sin pasar del 100 %: ya avisó, no repite.
    antes = despues;
    await apuntar(db, TipoMovimiento.gasto, 500, categoriaId: ocio, fecha: dia);
    despues = await resumen();
    expect(
      AvisoPresupuesto.alApuntar(
        antes: antes,
        despues: despues,
        categoriaId: ocio,
      ),
      isNull,
    );

    antes = despues;
    await apuntar(
      db,
      TipoMovimiento.gasto,
      3100,
      categoriaId: ocio,
      fecha: dia,
    );
    despues = await resumen();
    final pasado = AvisoPresupuesto.alApuntar(
      antes: antes,
      despues: despues,
      categoriaId: ocio,
    )!;
    expect(pasado.nivel, NivelPresupuesto.superado);
    expect(pasado.texto, 'Te has pasado 12,00\u00A0€ en Ocio');

    // Global: 50 € de límite y un gasto en una categoría sin presupuesto.
    await repo.guardarGlobal(5000);
    antes = await resumen();
    expect(antes.global!.nivel, NivelPresupuesto.superado);
    await repo.guardarGlobal(30000);
    antes = await resumen();
    await apuntar(
      db,
      TipoMovimiento.gasto,
      7000,
      categoriaId: ids['Salud'],
      fecha: dia,
    );
    despues = await resumen();
    expect(
      AvisoPresupuesto.alApuntar(
        antes: antes,
        despues: despues,
        categoriaId: ids['Salud']!,
      )!.texto,
      'Llevas el 80 % del presupuesto del mes: quedan 58,00\u00A0€',
    );
  });
}
