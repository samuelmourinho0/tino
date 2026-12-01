import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/router.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/repositories/cuentas_repository.dart';
import 'package:tino/features/avisos/avisos_apple_pay_screen.dart';
import 'package:tino/features/inicio/inicio_screen.dart';
import 'package:tino/features/nuevo_movimiento/nuevo_movimiento_screen.dart';
import 'package:tino/features/nuevo_movimiento/widgets/visor_importe.dart';

import 'ayudantes.dart';

/// Avisos de Apple Pay en Flutter: enlaces con importe, nota y cuenta,
/// avisos tocados (con la app abierta y cerrada) y la pantalla del menú ☰.
void main() {
  setUpAll(prepararTests);

  final calculadora = find.byType(NuevoMovimientoScreen);

  /// Solo lo que hay dentro de la calculadora (debajo sigue la principal).
  Finder enCalculadora(Finder buscado) =>
      find.descendant(of: calculadora, matching: buscado);

  /// Lo escrito en el visor de la calculadora ("12,50", "7"…).
  String visor(WidgetTester tester) =>
      tester.widget<VisorImporte>(find.byType(VisorImporte)).expresion;

  Finder etiqueta(String patron) => find.bySemanticsLabel(RegExp(patron));

  Future<void> cerrar(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Cerrar'));
    await esperarEn(tester);
    expect(calculadora, findsNothing);
    expect(find.byType(InicioScreen), findsOneWidget);
  }

  Future<int> contarMovimientos(WidgetTester tester, AppDatabase db) async =>
      (await tester.runAsync(() => db.select(db.movimientos).get()))!.length;

  for (final MapEntry(key: nombre, value: (tamano, margenes))
      in iphones.entries) {
    testWidgets('$nombre: importe + nota + cuenta abre la calculadora '
        'rellena, sin guardar nada', (tester) async {
      simularPantalla(tester, tamano, margenes);
      final db = baseDatosDePrueba();
      await montarApp(tester, db);

      await abrirEnlace(
        tester,
        'tino://nuevo?importe=12.50&nota=Mercadona&cuenta=revolut',
      );
      expect(tester.takeException(), isNull);
      expect(calculadora, findsOneWidget);
      expect(enCalculadora(find.textContaining('12,50')), findsWidgets);
      expect(enCalculadora(find.text('Mercadona')), findsOneWidget);
      expect(enCalculadora(find.text('Revolut')), findsOneWidget);
      expect(find.text('Sin categoría'), findsOneWidget);
      expect(find.text('Elegir categoría'), findsOneWidget); // el botón
      expect(find.byType(SnackBar), findsNothing); // nada que avisar
      // Abrir el enlace no guarda nada.
      expect(await contarMovimientos(tester, db), 0);

      await cerrar(tester);
      expect(await contarMovimientos(tester, db), 0);
      await desmontarApp(tester);
    });
  }

  testWidgets('guardar el pago: elijo la categoría y se apunta en su cuenta', (
    tester,
  ) async {
    final db = baseDatosDePrueba();
    await montarApp(tester, db);
    await abrirEnlace(
      tester,
      'tino://nuevo?importe=12.50&nota=Mercadona&cuenta=Revolut',
    );
    await tester.tap(find.text('Elegir categoría'));
    await esperarEn(tester);
    await tester.tap(find.text('Comida/Súper').last);
    await esperarEn(tester);
    expect(find.text('Gasto de 12,50 € en Comida/Súper'), findsOneWidget);

    final guardados = (await tester.runAsync(
      () => db.select(db.movimientos).get(),
    ))!;
    expect(guardados, hasLength(1));
    expect(guardados.single.importe, 1250);
    expect(guardados.single.nota, 'Mercadona');
    expect(guardados.single.cuentaId, 2); // Revolut
    await desmontarApp(tester);
  });

  testWidgets('propone la categoría del último gasto con la misma nota', (
    tester,
  ) async {
    final db = baseDatosDePrueba();
    await tester.runAsync(() async {
      final cat = {
        for (final c in await db.select(db.categorias).get()) c.nombre: c.id,
      };
      await apuntar(
        db,
        TipoMovimiento.gasto,
        3000,
        categoriaId: cat['Ocio'],
        nota: 'Mercadona',
        fecha: DateTime(2026, 9, 1),
      );
      await apuntar(
        db,
        TipoMovimiento.gasto,
        4000,
        categoriaId: cat['Comida/Súper'],
        nota: 'MERCADONA',
        fecha: DateTime(2026, 10, 1),
      );
    });
    await montarApp(tester, db);

    await abrirEnlace(tester, 'tino://nuevo?importe=12.50&nota=mercadoná');
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await esperarEn(tester);
    expect(etiqueta(r'^Categoría: Comida/Súper\.'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget); // ya no pide categoría
    await cerrar(tester);

    // Con categoría en el enlace, manda la del enlace.
    await abrirEnlace(tester, 'tino://nuevo?nota=Mercadona&categoria=Ocio');
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await esperarEn(tester);
    expect(etiqueta(r'^Categoría: Ocio\.'), findsOneWidget);
    await cerrar(tester);

    // Sin coincidencia: sin categoría.
    await abrirEnlace(tester, 'tino://nuevo?nota=Lidl');
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await esperarEn(tester);
    expect(find.text('Sin categoría'), findsOneWidget);
    await cerrar(tester);
    await desmontarApp(tester);
  });

  testWidgets('cuenta inexistente o archivada e importe no válido: avisa', (
    tester,
  ) async {
    final db = baseDatosDePrueba();
    await tester.runAsync(() => CuentasRepository(db).archivar(3)); // Efectivo
    await montarApp(tester, db);

    await abrirEnlace(tester, 'tino://nuevo?importe=-12.50&cuenta=Bankinter');
    expect(tester.takeException(), isNull);
    expect(calculadora, findsOneWidget);
    expect(
      find.text(
        'El importe del enlace no vale: escríbelo tú\n'
        'No encuentro la cuenta «Bankinter»',
      ),
      findsOneWidget,
    );
    // Sin importe y con la cuenta de siempre (la primera: ABANCA).
    expect(enCalculadora(find.text('ABANCA')), findsOneWidget);
    expect(enCalculadora(find.textContaining('12,50')), findsNothing);
    await cerrar(tester);
    await tester.pump(const Duration(seconds: 5));
    await esperarEn(tester);

    await abrirEnlace(tester, 'tino://nuevo?cuenta=efectivo');
    expect(find.text('No encuentro la cuenta «efectivo»'), findsOneWidget);
    expect(enCalculadora(find.text('ABANCA')), findsOneWidget);
    await cerrar(tester);
    await tester.pump(const Duration(seconds: 5));
    await desmontarApp(tester);
  });

  group('aviso tocado con la app abierta', () {
    testWidgets('calculadora con algo escrito: no se toca y se avisa', (
      tester,
    ) async {
      simularCanalAvisos(tester, permiso: 'activado');
      final db = baseDatosDePrueba();
      await montarApp(tester, db);
      await abrirEnlace(tester, 'tino://nuevo?categoria=Ocio');
      await tester.tap(find.bySemanticsLabel('5'));
      await tester.pump();
      final antes = tester.state(calculadora);

      await tocarAviso(
        tester,
        'aviso-1',
        'tino://nuevo?importe=12.50&nota=Mercadona',
      );
      expect(tester.takeException(), isNull);
      expect(tester.state(calculadora), same(antes));
      expect(etiqueta(r'^Categoría: Ocio\.'), findsOneWidget);
      expect(enCalculadora(find.text('Mercadona')), findsNothing);
      expect(
        find.text(
          'Termina o cierra el movimiento abierto para apuntar el pago de '
          '12,50 €',
        ),
        findsOneWidget,
      );
      await cerrar(tester);
      await tester.pump(const Duration(seconds: 5));
      await desmontarApp(tester);
    });

    testWidgets('calculadora vacía: se sustituye por la del aviso', (
      tester,
    ) async {
      simularCanalAvisos(tester, permiso: 'activado');
      await montarApp(tester, baseDatosDePrueba());
      appRouter.go('/nuevo?tipo=ingreso');
      await esperarEn(tester);
      final antes = tester.state(calculadora);

      await tocarAviso(
        tester,
        'aviso-1',
        'tino://nuevo?importe=12.50&nota=Mercadona&cuenta=ABANCA',
      );
      expect(tester.takeException(), isNull);
      expect(calculadora, findsOneWidget);
      expect(tester.state(calculadora), isNot(same(antes)));
      expect(enCalculadora(find.textContaining('12,50')), findsWidgets);
      expect(enCalculadora(find.text('Mercadona')), findsOneWidget);
      expect(find.textContaining('Termina o cierra'), findsNothing);
      // Al cerrar, a la principal.
      await cerrar(tester);
      await desmontarApp(tester);
    });

    testWidgets('desde otra pantalla, encima de la principal', (tester) async {
      simularCanalAvisos(tester, permiso: 'activado');
      await montarApp(tester, baseDatosDePrueba());
      appRouter.go('/estadisticas');
      await esperarEn(tester);
      await tocarAviso(tester, 'aviso-1', 'tino://nuevo?importe=3&nota=Bar');
      expect(visor(tester), '3');
      await cerrar(tester);
      await desmontarApp(tester);
    });
  });

  testWidgets('aviso tocado con la app cerrada: se abre al arrancar, una vez', (
    tester,
  ) async {
    final llamadas = simularCanalAvisos(
      tester,
      permiso: 'activado',
      pendiente: {'id': 'aviso-7', 'url': 'tino://nuevo?importe=7&nota=Bar'},
    );
    await montarApp(tester, baseDatosDePrueba());
    expect(llamadas.where((m) => m == 'obtenerPendiente'), hasLength(1));
    expect(calculadora, findsOneWidget);
    expect(visor(tester), '7');
    expect(enCalculadora(find.text('Bar')), findsOneWidget);
    await cerrar(tester);

    // El mismo aviso otra vez (no debería pasar): no se vuelve a abrir.
    await tocarAviso(tester, 'aviso-7', 'tino://nuevo?importe=7&nota=Bar');
    expect(calculadora, findsNothing);
    // Otro pago igual es otro aviso (otro id): sí se abre.
    await tocarAviso(tester, 'aviso-8', 'tino://nuevo?importe=7&nota=Bar');
    expect(calculadora, findsOneWidget);
    await cerrar(tester);
    await desmontarApp(tester);
  });

  group('pantalla Avisos de Apple Pay', () {
    for (final MapEntry(key: nombre, value: (tamano, margenes))
        in iphones.entries) {
      testWidgets('$nombre: cabe entera y se puede bajar hasta el final', (
        tester,
      ) async {
        simularPantalla(tester, tamano, margenes);
        simularCanalAvisos(tester, permiso: 'denegado');
        await montarApp(tester, baseDatosDePrueba());
        appRouter.go('/avisos');
        await esperarEn(tester);
        expect(tester.takeException(), isNull);
        expect(find.byType(AvisosApplePayScreen), findsOneWidget);
        expect(find.text('Denegadas'), findsOneWidget);

        // Botones de al menos 44 pt.
        for (final texto in ['Activar notificaciones', 'Probar aviso']) {
          final boton = find.ancestor(
            of: find.text(texto),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          );
          expect(tester.getSize(boton).height, greaterThanOrEqualTo(44));
        }

        await tester.scrollUntilVisible(
          find.textContaining('tarjeta física'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(tester.takeException(), isNull);
        await desmontarApp(tester);
      });
    }

    testWidgets('activar notificaciones y probar aviso', (tester) async {
      final llamadas = simularCanalAvisos(tester);
      await montarApp(tester, baseDatosDePrueba());
      appRouter.go('/avisos');
      await esperarEn(tester);
      expect(find.text('Sin decidir'), findsOneWidget);

      await tester.tap(find.text('Activar notificaciones'));
      await esperarEn(tester);
      expect(llamadas, contains('pedirPermiso'));
      expect(find.text('Activadas'), findsOneWidget);
      expect(find.text('Activar notificaciones'), findsNothing);

      await tester.tap(find.text('Probar aviso'));
      await esperarEn(tester);
      expect(llamadas, contains('probarAviso'));
      expect(find.textContaining('Aviso de prueba en 5 segundos'), findsOne);
      await desmontarApp(tester);
    });

    testWidgets('denegadas: el botón abre los ajustes', (tester) async {
      final llamadas = simularCanalAvisos(tester, permiso: 'denegado');
      await montarApp(tester, baseDatosDePrueba());
      appRouter.go('/avisos');
      await esperarEn(tester);

      await tester.tap(find.text('Activar notificaciones'));
      await esperarEn(tester);
      expect(llamadas, contains('abrirAjustes'));
      expect(llamadas, isNot(contains('pedirPermiso')));

      // Probar sin permiso: lo dice.
      await tester.tap(find.text('Probar aviso'));
      await esperarEn(tester);
      expect(find.textContaining('activa antes las notificaciones'), findsOne);
      await desmontarApp(tester);
    });

    testWidgets('está en el menú ☰', (tester) async {
      simularCanalAvisos(tester);
      await montarApp(tester, baseDatosDePrueba());
      await tester.tap(find.byTooltip('Menú'));
      await esperarEn(tester);
      await tester.scrollUntilVisible(
        find.text('Avisos de Apple Pay'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Avisos de Apple Pay'));
      await esperarEn(tester);
      expect(find.byType(AvisosApplePayScreen), findsOneWidget);
      await desmontarApp(tester);
    });
  });
}
