import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/router.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/periodo.dart';
import 'package:tino/data/repositories/categorias_repository.dart';
import 'package:tino/data/repositories/recurrentes_repository.dart';
import 'package:tino/features/estadisticas/estadisticas_screen.dart';
import 'package:tino/providers/periodo_providers.dart';

import 'ayudantes.dart';

/// Agosto y septiembre de 2026 (ya pasados, así los números no dependen
/// del día en que se pasen los tests):
///
/// - Agosto: Comida 100 €, Ocio 50 € → gastos 150 €; nómina 500 €.
/// - Septiembre: Comida 120 €, Ocio 30 €, Regalos 45 € (categoría que
///   luego se archiva) y Spotify 10,99 € (apuntado por un recurrente)
///   → gastos 205,99 €; nómina 500 € + padres 150 € → ingresos 650 €.
///   Y una transferencia de 100 € que no cuenta.
Future<void> _cargarDatos(AppDatabase db) async {
  final cat = {
    for (final c in await db.select(db.categorias).get()) c.nombre: c.id,
  };
  Future<void> en(DateTime dia, TipoMovimiento tipo, int importe, String? c) =>
      apuntar(db, tipo, importe, categoriaId: cat[c], fecha: dia);

  final ago = DateTime(2026, 8, 10, 12);
  await en(ago, TipoMovimiento.gasto, 10000, 'Comida/Súper');
  await en(ago, TipoMovimiento.gasto, 5000, 'Ocio');
  await en(ago, TipoMovimiento.ingreso, 50000, 'Nómina');

  final sep = DateTime(2026, 9, 12, 12);
  await en(sep, TipoMovimiento.gasto, 12000, 'Comida/Súper');
  await en(sep, TipoMovimiento.gasto, 3000, 'Ocio');
  await en(sep, TipoMovimiento.gasto, 4500, 'Regalos');
  await en(sep, TipoMovimiento.ingreso, 50000, 'Nómina');
  await en(sep, TipoMovimiento.ingreso, 15000, 'Padres');
  await apuntar(
    db,
    TipoMovimiento.transferencia,
    10000,
    destinoId: 2,
    fecha: sep,
  );

  // Spotify: un recurrente que apunta el del 15 de septiembre. Luego se
  // pausa para que al abrir la app no apunte más meses.
  final recurrentes = RecurrentesRepository(db);
  final id = await recurrentes.crear(
    RecurrentesCompanion.insert(
      tipo: TipoMovimiento.gasto,
      importe: 1099,
      cuentaId: 2,
      categoriaId: Value(cat['Suscripciones']),
      nota: const Value('Spotify'),
      frecuencia: Frecuencia.mensual,
      fechaInicio: DateTime(2026, 9, 15),
      proximaFecha: DateTime(2026, 9, 15),
    ),
  );
  await recurrentes.generarPendientes(
    ahora: DateTime(2026, 9, 20),
    paraRevisar: false,
  );
  await (db.update(db.recurrentes)..where((r) => r.id.equals(id))).write(
    const RecurrentesCompanion(activo: Value(false)),
  );

  final regalos = (await CategoriasRepository(db).obtener(cat['Regalos']!))!;
  await CategoriasRepository(db).archivar(regalos);
}

void main() {
  setUpAll(prepararTests);

  for (final MapEntry(key: nombre, value: (tamano, margenes))
      in iphones.entries) {
    for (final brillo in Brightness.values) {
      final modo = brillo == Brightness.dark ? 'oscuro' : 'claro';

      Future<void> preparar(WidgetTester tester) async {
        simularPantalla(tester, tamano, margenes);
        tester.platformDispatcher.platformBrightnessTestValue = brillo;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      }

      /// Baja por toda la pantalla comprobando que nada se desborda (las
      /// listas solo construyen lo que está a la vista).
      Future<void> recorrer(WidgetTester tester) async {
        for (var i = 0; i < 12; i++) {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -250),
          );
          await esperarEn(tester);
          expect(tester.takeException(), isNull);
        }
      }

      testWidgets('$nombre ($modo): estadísticas con datos', (tester) async {
        await preparar(tester);
        final db = baseDatosDePrueba();
        await tester.runAsync(() => _cargarDatos(db));
        await montarApp(tester, db);

        appRouter.go('/estadisticas');
        await esperarEn(tester);
        final contenedor = ProviderScope.containerOf(
          tester.element(find.byType(EstadisticasScreen)),
        );
        contenedor
            .read(periodoProvider.notifier)
            .cambiar(Periodo.de(TipoPeriodo.mes, DateTime(2026, 9)));
        await esperarEn(tester);
        expect(tester.takeException(), isNull);
        expect(
          Theme.of(tester.element(find.byType(EstadisticasScreen))).brightness,
          brillo,
        );

        // Resumen: la transferencia no cuenta; el recurrente sí.
        expect(find.text('Comparado con agosto 2026'), findsOneWidget);
        expect(find.text('205,99\u00A0€'), findsOneWidget);
        expect(find.text('650,00\u00A0€'), findsOneWidget);
        expect(find.text('+444,01\u00A0€'), findsOneWidget);
        // Gastos +55,99 € (+37 %): en ámbar; ingresos +150 € (+30 %).
        expect(
          find.bySemanticsLabel(RegExp(r'^Sube 55,99.*\+37')),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(RegExp(r'^Sube 150,00.*\+30')),
          findsOneWidget,
        );

        // Desglose: la categoría archivada sigue saliendo.
        await tester.dragUntilVisible(
          find.textContaining('archivada'),
          find.byType(Scrollable).first,
          const Offset(0, -150),
        );
        expect(find.textContaining('Regalos'), findsWidgets);
        expect(
          find.bySemanticsLabel(
            RegExp(r'^Comida/Súper: 120,00.*58 por ciento'),
          ),
          findsOneWidget,
        );

        // Evolución: media de agosto y septiembre (355,99 / 2).
        await tester.dragUntilVisible(
          find.textContaining('Media de gastos'),
          find.byType(Scrollable).first,
          const Offset(0, -150),
        );
        expect(find.text('Media de gastos 178,00\u00A0€'), findsOneWidget);

        // Media diaria: 205,99 / 30 días y 150 / 31 días.
        await recorrer(tester);
        expect(find.text('Lo gastado entre 30 días'), findsOneWidget);
        expect(find.textContaining('6,87\u00A0€'), findsWidgets);
        expect(
          find.text('Periodo anterior: 4,84\u00A0€ al día'),
          findsOneWidget,
        );

        // Tocar "ago" en el gráfico cambia el periodo a agosto.
        await tester.dragUntilVisible(
          find.bySemanticsLabel('Ver agosto 2026'),
          find.byType(Scrollable).first,
          const Offset(0, 150),
        );
        await tester.tap(find.bySemanticsLabel('Ver agosto 2026'));
        await esperarEn(tester);
        expect(contenedor.read(periodoProvider).inicio, DateTime(2026, 8));
        await tester.dragUntilVisible(
          find.text('Comparado con julio 2026'),
          find.byType(Scrollable).first,
          const Offset(0, 300),
        );
        expect(find.text('150,00\u00A0€'), findsWidgets);

        await desmontarApp(tester);
      }, timeout: const Timeout(Duration(seconds: 90)));

      testWidgets('$nombre ($modo): estadísticas sin datos', (tester) async {
        await preparar(tester);
        final db = baseDatosDePrueba();
        await montarApp(tester, db);
        appRouter.go('/estadisticas');
        await esperarEn(tester);
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Sin gastos ni ingresos'), findsOneWidget);
        // Sin gráficos vacíos ni medias divididas entre cero.
        expect(find.textContaining('Media diaria'), findsNothing);
        expect(find.textContaining('Evolución'), findsNothing);
        await recorrer(tester);
        await desmontarApp(tester);
      }, timeout: const Timeout(Duration(seconds: 60)));
    }
  }
}
