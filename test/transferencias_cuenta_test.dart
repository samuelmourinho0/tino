import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/estadisticas.dart';
import 'package:tino/data/models/periodo.dart';
import 'package:tino/data/models/resumen_periodo.dart';
import 'package:tino/data/models/vista_estadisticas.dart';
import 'package:tino/data/repositories/cuentas_repository.dart';
import 'package:tino/data/repositories/estadisticas_repository.dart';
import 'package:tino/data/repositories/movimientos_repository.dart';
import 'package:tino/data/repositories/presupuestos_repository.dart';
import 'package:tino/data/repositories/recurrentes_repository.dart';
import 'package:tino/providers/datos_providers.dart';
import 'package:tino/providers/estadisticas_providers.dart';
import 'package:tino/providers/periodo_providers.dart';

import 'ayudantes.dart';

/// Con una cuenta filtrada, las transferencias cuentan como dinero que
/// entra (ingreso) o sale (gasto) de ella. Con todas las cuentas, no.
///
/// Cuentas por defecto: ABANCA (1), Revolut (2) y Efectivo (3).
void main() {
  const abanca = 1;
  const revolut = 2;
  const efectivo = 3;

  late AppDatabase db;
  late Map<String, int> cat;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    cat = {
      for (final c in await db.select(db.categorias).get()) c.nombre: c.id,
    };
  });
  tearDown(() => db.close());

  final noviembre = DateTime(2026, 11);
  final diciembre = DateTime(2026, 12);
  final dia = DateTime(2026, 11, 2, 12);

  /// El ejemplo: nómina de 500 € en ABANCA y 100 € de ABANCA a Revolut.
  Future<void> ejemplo({DateTime? fecha}) async {
    await apuntar(
      db,
      TipoMovimiento.ingreso,
      50000,
      categoriaId: cat['Nómina'],
      fecha: fecha ?? dia,
    );
    await apuntar(
      db,
      TipoMovimiento.transferencia,
      10000,
      destinoId: revolut,
      fecha: fecha ?? dia,
    );
  }

  /// Lo que calculan la pantalla principal y la de Movimientos.
  Future<ResumenPeriodo> resumen(int? cuentaId) async {
    final movimientos = await MovimientosRepository(db)
        .observarEnRango(desde: noviembre, hasta: diciembre, cuentaId: cuentaId)
        .first;
    return ResumenPeriodo.calcular(movimientos, cuentaId: cuentaId);
  }

  /// Lo que calcula Estadísticas (en SQL).
  Future<Totales> totales(int? cuentaId) => EstadisticasRepository(db)
      .observarTotales(desde: noviembre, hasta: diciembre, cuentaId: cuentaId)
      .first;

  group('pantalla principal y Movimientos', () {
    test(
      'el ejemplo con ABANCA, con Revolut y con todas las cuentas',
      () async {
        await ejemplo();

        final a = await resumen(abanca);
        expect((a.ingresos, a.gastos, a.saldo), (50000, 10000, 40000));
        expect(a.transferenciasSalientes, 10000);
        expect(a.transferenciasEntrantes, 0);
        // El anillo de categorías no la mezcla con ninguna categoría.
        expect(a.gastoPorCategoria, isEmpty);

        final r = await resumen(revolut);
        expect((r.ingresos, r.gastos, r.saldo), (10000, 0, 10000));
        expect(r.transferenciasEntrantes, 10000);
        expect(r.transferenciasSalientes, 0);

        // Todas: mover dinero entre tus cuentas no es ni gasto ni ingreso.
        final t = await resumen(null);
        expect((t.ingresos, t.gastos, t.saldo), (50000, 0, 50000));
        expect(t.transferenciasSalientes, 0);
        expect(t.transferenciasEntrantes, 0);
      },
    );

    test('una que entra y otra que sale en la misma cuenta', () async {
      // Revolut: llegan 100 € de ABANCA, salen 30 € a Efectivo y gasta
      // 20 € en Ocio.
      await apuntar(
        db,
        TipoMovimiento.transferencia,
        10000,
        destinoId: revolut,
        fecha: dia,
      );
      await apuntar(
        db,
        TipoMovimiento.transferencia,
        3000,
        cuentaId: revolut,
        destinoId: efectivo,
        fecha: dia,
      );
      await apuntar(
        db,
        TipoMovimiento.gasto,
        2000,
        cuentaId: revolut,
        categoriaId: cat['Ocio'],
        fecha: dia,
      );
      final saldos = await CuentasRepository(db).observarSaldos().first;

      final r = await resumen(revolut);
      expect(r.ingresos, 10000);
      expect(r.gastos, 5000); // 20 € de Ocio + 30 € a Efectivo
      expect(r.saldo, 5000);
      expect(r.transferenciasEntrantes, 10000);
      expect(r.transferenciasSalientes, 3000);
      expect(r.gastoPorCategoria, {cat['Ocio']: 2000});
      // El saldo del periodo es justo lo que ha cambiado la cuenta (el
      // saldo del chip): saldo inicial 0 y nada más en ella.
      expect(saldos[revolut], r.saldo);

      // Por categoría: las dos transferencias juntas, con su neto.
      final grupos = agruparPorCategoria(r.movimientos, cuentaId: revolut);
      final transferencias = grupos.last;
      expect(transferencias.tipo, TipoMovimiento.transferencia);
      expect(transferencias.movimientos, hasLength(2));
      expect(transferencias.neto, 7000); // +100 − 30
      expect(grupos.first.neto, -2000); // Ocio
      // Por fecha: el día suma lo mismo que el saldo.
      expect(agruparPorDia(r.movimientos, cuentaId: revolut).single.neto, 5000);

      // Lo mismo en Estadísticas.
      expect(
        await totales(revolut),
        const Totales(
          gastos: 5000,
          ingresos: 10000,
          transferenciasSalientes: 3000,
          transferenciasEntrantes: 10000,
        ),
      );

      // Con todas las cuentas, las transferencias no suman nada.
      final t = await resumen(null);
      expect((t.ingresos, t.gastos), (0, 2000));
      final gruposTodas = agruparPorCategoria(t.movimientos);
      expect(gruposTodas.last.neto, 0);
      expect(gruposTodas.last.total, 13000);
      expect(agruparPorDia(t.movimientos).single.neto, -2000);
    });

    test('signo de cada transferencia y lo que llega en otra divisa', () async {
      await db
          .into(db.movimientos)
          .insert(
            MovimientosCompanion.insert(
              tipo: TipoMovimiento.transferencia,
              importe: 10000,
              cuentaId: abanca,
              cuentaDestinoId: const Value(revolut),
              importeDestino: const Value(9500),
              fecha: dia,
            ),
          );
      final m = (await resumen(null)).movimientos.single;
      expect(m.efectoEnSaldo(cuentaId: abanca), -10000);
      expect(m.efectoEnSaldo(cuentaId: revolut), 9500);
      expect(m.efectoEnSaldo(cuentaId: efectivo), 0);
      expect(m.efectoEnSaldo(), 0);
      expect((await resumen(revolut)).ingresos, 9500);
      expect((await totales(revolut)).ingresos, 9500);
      expect((await totales(abanca)).gastos, 10000);
    });

    test(
      'las transferencias recurrentes cuentan en cuanto se generan',
      () async {
        final recurrentes = RecurrentesRepository(db);
        await recurrentes.crear(
          RecurrentesCompanion.insert(
            tipo: TipoMovimiento.transferencia,
            importe: 10000,
            cuentaId: abanca,
            cuentaDestinoId: const Value(revolut),
            nota: const Value('Ahorro'),
            frecuencia: Frecuencia.mensual,
            fechaInicio: DateTime(2026, 11, 2),
            proximaFecha: DateTime(2026, 11, 2),
          ),
        );
        expect((await resumen(abanca)).gastos, 0);

        await recurrentes.generarPendientes(
          ahora: DateTime(2026, 11, 3),
          paraRevisar: false,
        );
        expect((await resumen(abanca)).gastos, 10000);
        expect((await resumen(revolut)).ingresos, 10000);
        expect((await resumen(null)).gastos, 0);
        expect((await totales(abanca)).transferenciasSalientes, 10000);
        expect((await totales(revolut)).transferenciasEntrantes, 10000);
      },
    );
  });

  group('Estadísticas', () {
    test('el ejemplo en el resumen y en la evolución mensual', () async {
      await ejemplo();
      // Un mes antes, solo un gasto: la evolución también lo enseña.
      await apuntar(
        db,
        TipoMovimiento.gasto,
        1500,
        categoriaId: cat['Ocio'],
        fecha: DateTime(2026, 10, 10),
      );

      expect(
        await totales(abanca),
        const Totales(
          gastos: 10000,
          ingresos: 50000,
          transferenciasSalientes: 10000,
        ),
      );
      expect(
        await totales(revolut),
        const Totales(ingresos: 10000, transferenciasEntrantes: 10000),
      );
      expect(await totales(null), const Totales(ingresos: 50000));

      final repo = EstadisticasRepository(db);
      Future<Map<DateTime, Totales>> porMes(int? cuentaId) => repo
          .observarPorMes(
            desde: DateTime(2025, 12),
            hasta: diciembre,
            cuentaId: cuentaId,
          )
          .first;
      // Con filtro, la misma regla que el resumen (los números cuadran).
      expect(await porMes(abanca), {
        DateTime(2026, 10): const Totales(gastos: 1500),
        noviembre: await totales(abanca),
      });
      expect(await porMes(revolut), {noviembre: await totales(revolut)});
      // Sin filtro, como siempre: sin transferencias.
      expect(await porMes(null), {
        DateTime(2026, 10): const Totales(gastos: 1500),
        noviembre: const Totales(ingresos: 50000),
      });

      // El gasto por categoría y por día no llevan transferencias nunca.
      expect(
        await repo
            .observarGastoPorCategoria(
              desde: noviembre,
              hasta: diciembre,
              cuentaId: abanca,
            )
            .first,
        isEmpty,
      );
      expect(
        await repo
            .observarGastoPorDia(
              desde: noviembre,
              hasta: diciembre,
              cuentaId: abanca,
            )
            .first,
        isEmpty,
      );
    });

    test('comparativa con el periodo anterior: la misma regla en los dos', () async {
      // Septiembre (anterior), en ABANCA: nómina 500 €, Ocio 30 € y 50 € a
      // Revolut. Octubre: nómina 500 € y 100 € a Revolut.
      final sep = DateTime(2026, 9, 10, 12);
      final oct = DateTime(2026, 10, 10, 12);
      await ejemplo(fecha: oct);
      await apuntar(
        db,
        TipoMovimiento.ingreso,
        50000,
        categoriaId: cat['Nómina'],
        fecha: sep,
      );
      await apuntar(
        db,
        TipoMovimiento.gasto,
        3000,
        categoriaId: cat['Ocio'],
        fecha: sep,
      );
      await apuntar(
        db,
        TipoMovimiento.transferencia,
        5000,
        destinoId: revolut,
        fecha: sep,
      );

      final contenedor = ProviderContainer(
        overrides: [baseDatosProvider.overrideWithValue(db)],
      );
      addTearDown(contenedor.dispose);
      contenedor
          .read(periodoProvider.notifier)
          .cambiar(Periodo.de(TipoPeriodo.mes, oct));

      Future<ResumenEstadisticas> leer(int? cuentaId) async {
        contenedor.read(cuentaFiltroProvider.notifier).seleccionar(cuentaId);
        final escucha = contenedor.listen(
          resumenEstadisticasProvider,
          (_, _) {},
        );
        addTearDown(escucha.close);
        for (var i = 0; i < 50 && escucha.read() == null; i++) {
          await pumpEventQueue();
        }
        return escucha.read()!;
      }

      final a = await leer(abanca);
      expect(
        a.totales,
        const Totales(
          gastos: 10000,
          ingresos: 50000,
          transferenciasSalientes: 10000,
        ),
      );
      expect(
        a.anterior,
        const Totales(
          gastos: 8000, // 30 € de Ocio + 50 € a Revolut
          ingresos: 50000,
          transferenciasSalientes: 5000,
        ),
      );
      expect((a.difGastos!.actual, a.difGastos!.anterior), (10000, 8000));
      expect((a.difBalance!.actual, a.difBalance!.anterior), (40000, 42000));
      expect(a.difIngresos!.centimos, 0);
      // Desglose: Ocio (0 € este mes, 30 € antes) y, al final, la fila de
      // las transferencias: 100 % de lo que salió de ABANCA en octubre.
      expect(a.categorias.map((f) => f.categoria?.nombre), ['Ocio', null]);
      final fila = a.categorias.last;
      expect(fila.esTransferencias, isTrue);
      expect(fila.centimos, 10000);
      expect(fila.porcentaje, 100);
      expect(
        (fila.diferencia!.actual, fila.diferencia!.anterior),
        (10000, 5000),
      );

      // Revolut: lo que le llega son sus ingresos; no hay fila (no sale nada).
      final r = await leer(revolut);
      expect(
        r.totales,
        const Totales(ingresos: 10000, transferenciasEntrantes: 10000),
      );
      expect((r.difIngresos!.actual, r.difIngresos!.anterior), (10000, 5000));
      expect(r.categorias, isEmpty);

      // Todas las cuentas: como siempre, sin transferencias ni su fila.
      final t = await leer(null);
      expect(t.totales, const Totales(ingresos: 50000));
      expect(t.anterior, const Totales(gastos: 3000, ingresos: 50000));
      expect(t.categorias.map((f) => f.categoria?.nombre), ['Ocio']);
    });
  });

  test(
    'presupuestos, media diaria y proyección no cuentan transferencias',
    () async {
      // En el mes actual (la proyección solo existe en el mes en curso):
      // en ABANCA, Ocio 20 € y 100 € a Revolut.
      final ahora = DateTime.now();
      await apuntar(
        db,
        TipoMovimiento.gasto,
        2000,
        categoriaId: cat['Ocio'],
        fecha: ahora,
      );
      await apuntar(
        db,
        TipoMovimiento.transferencia,
        10000,
        destinoId: revolut,
        fecha: ahora,
      );

      // Presupuestos: global de 400 € y Ocio 160 €. Solo cuenta Ocio.
      final presupuestos = PresupuestosRepository(db);
      await presupuestos.guardarGlobal(40000);
      await presupuestos.crear(16000, {cat['Ocio']!});
      final estado = await presupuestos.resumenDelMes(ahora);
      expect(estado.global!.gastado, 2000);
      expect(estado.porCategoria[cat['Ocio']]!.gastado, 2000);

      // Media diaria y proyección, con y sin filtro: solo los 20 € de Ocio.
      final contenedor = ProviderContainer(
        overrides: [baseDatosProvider.overrideWithValue(db)],
      );
      addTearDown(contenedor.dispose);
      final periodo = contenedor.read(periodoProvider);

      Future<MediaDiariaEstadisticas> leer(int? cuentaId) async {
        contenedor.read(cuentaFiltroProvider.notifier).seleccionar(cuentaId);
        final escucha = contenedor.listen(mediaDiariaProvider, (_, _) {});
        addTearDown(escucha.close);
        for (var i = 0; i < 50 && escucha.read() == null; i++) {
          await pumpEventQueue();
        }
        return escucha.read()!;
      }

      final dias = diasParaMedia(periodo, ahora: ahora);
      final esperada = proyeccionFinDeMes(
        periodo,
        gastoHastaHoy: 2000,
        ahora: ahora,
      );
      for (final cuentaId in [abanca, null]) {
        final media = await leer(cuentaId);
        expect(media.media, mediaDiaria(2000, dias), reason: '$cuentaId');
        expect(media.proyeccion!.total, esperada!.total, reason: '$cuentaId');
        expect(media.gastoPorDia!.values, [2000], reason: '$cuentaId');
      }
      // El resumen de ese mismo mes, en cambio, sí la cuenta con filtro.
      expect(
        (await EstadisticasRepository(db)
                .observarTotales(
                  desde: periodo.inicio,
                  hasta: periodo.fin,
                  cuentaId: abanca,
                )
                .first)
            .gastos,
        12000,
      );
    },
  );
}
