import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/repositories/categorias_repository.dart';
import 'package:tino/features/inicio/inicio_screen.dart';
import 'package:tino/features/nuevo_movimiento/nuevo_movimiento_screen.dart';

import 'ayudantes.dart';

/// Hace lo mismo que iOS al abrir un enlace tino://: manda la URL entera a
/// Flutter por el canal de navegación (después del primer fotograma).
Future<void> abrirEnlace(WidgetTester tester, String url) async {
  final mensaje = SystemChannels.navigation.codec.encodeMethodCall(
    MethodCall('pushRouteInformation', {'location': url, 'state': null}),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    mensaje,
    (_) {},
  );
  await esperarEn(tester);
}

void main() {
  setUpAll(prepararTests);

  Finder etiqueta(String patron) => find.bySemanticsLabel(RegExp(patron));
  final calculadora = find.byType(NuevoMovimientoScreen);

  /// El tipo marcado en el interruptor Gasto | Ingreso | Transferencia.
  void esTipo(WidgetTester tester, String tipo) => expect(
    tester.getSemantics(find.bySemanticsLabel(tipo)),
    isSemantics(isSelected: true),
  );

  Future<void> cerrar(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Cerrar'));
    await esperarEn(tester);
    // Se vuelve a la principal, nunca a una pantalla vacía.
    expect(calculadora, findsNothing);
    expect(find.byType(InicioScreen), findsOneWidget);
  }

  for (final MapEntry(key: nombre, value: (tamano, margenes))
      in iphones.entries) {
    testWidgets('$nombre: tino://nuevo abre la calculadora encima de la '
        'principal', (tester) async {
      simularPantalla(tester, tamano, margenes);
      await montarApp(tester, baseDatosDePrueba());

      await abrirEnlace(tester, 'tino://nuevo?categoria=Ocio');
      expect(tester.takeException(), isNull);
      expect(calculadora, findsOneWidget);
      expect(etiqueta(r'^Categoría: Ocio\.'), findsOneWidget);
      esTipo(tester, 'Gasto');
      await cerrar(tester);

      // Sin categoría (las tres formas).
      for (final url in ['tino://nuevo', 'tino://nuevo/', 'tino:///nuevo']) {
        await abrirEnlace(tester, url);
        expect(calculadora, findsOneWidget, reason: url);
        expect(find.text('Sin categoría'), findsOneWidget, reason: url);
        await cerrar(tester);
      }

      // Una que no existe: aviso en la píldora, unos segundos.
      await abrirEnlace(tester, 'tino://nuevo?categoria=Gimnasio');
      expect(tester.takeException(), isNull);
      expect(find.text('No encuentro la categoría «Gimnasio»'), findsOneWidget);
      expect(find.text('Elegir categoría'), findsOneWidget); // el botón
      await tester.pump(const Duration(seconds: 5));
      await esperarEn(tester); // el fundido del aviso
      expect(find.textContaining('No encuentro'), findsNothing);
      expect(find.text('Sin categoría'), findsOneWidget);
      await cerrar(tester);

      await desmontarApp(tester);
    });
  }

  testWidgets('mayúsculas, tildes, codificación e ingresos', (tester) async {
    simularPantalla(
      tester,
      iphones['iPhone 13 mini']!.$1,
      iphones['iPhone 13 mini']!.$2,
    );
    await montarApp(tester, baseDatosDePrueba());

    for (final url in [
      'tino://nuevo?categoria=Comida%2FS%C3%BAper',
      'tino://nuevo?categoria=Comida/Súper',
      'tino://nuevo/?categoria=comida/super',
      'tino:///nuevo?categoria=COMIDA%2FSUPER',
    ]) {
      await abrirEnlace(tester, url);
      expect(
        etiqueta(r'^Categoría: Comida/Súper\.'),
        findsOneWidget,
        reason: url,
      );
      esTipo(tester, 'Gasto');
      await cerrar(tester);
    }

    // Nómina es de ingreso: se abre como ingreso.
    await abrirEnlace(tester, 'tino://nuevo?categoria=NOMINA');
    expect(etiqueta(r'^Categoría: Nómina\.'), findsOneWidget);
    esTipo(tester, 'Ingreso');
    await cerrar(tester);

    // Parámetro vacío: sin categoría y sin aviso.
    await abrirEnlace(tester, 'tino://nuevo?categoria=');
    expect(find.text('Sin categoría'), findsOneWidget);
    expect(find.textContaining('No encuentro'), findsNothing);
    await cerrar(tester);

    await desmontarApp(tester);
  });

  testWidgets('una categoría archivada no se usa', (tester) async {
    final db = baseDatosDePrueba();
    await tester.runAsync(() async {
      final repo = CategoriasRepository(db);
      final regalos = (await db.select(db.categorias).get()).firstWhere(
        (c) => c.nombre == 'Regalos',
      );
      await repo.archivar(regalos);
    });
    await montarApp(tester, db);

    await abrirEnlace(tester, 'tino://nuevo?categoria=regalos');
    expect(calculadora, findsOneWidget);
    expect(find.text('No encuentro la categoría «regalos»'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await esperarEn(tester); // el fundido del aviso
    await cerrar(tester);
    await desmontarApp(tester);
  });

  testWidgets('con la calculadora abierta, el enlace no la toca', (
    tester,
  ) async {
    await montarApp(tester, baseDatosDePrueba());
    await abrirEnlace(tester, 'tino://nuevo?categoria=Ocio');
    await tester.tap(find.bySemanticsLabel('5'));
    await tester.pump();
    final antes = tester.state(calculadora);

    await abrirEnlace(tester, 'tino://nuevo?categoria=Transporte');
    expect(calculadora, findsOneWidget);
    // La misma pantalla (mismo estado: lo escrito sigue ahí).
    expect(tester.state(calculadora), same(antes));
    expect(etiqueta(r'^Categoría: Ocio\.'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);

    await cerrar(tester);
    await desmontarApp(tester);
  });

  testWidgets('un enlace desconocido abre la principal', (tester) async {
    await montarApp(tester, baseDatosDePrueba());
    await abrirEnlace(tester, 'tino://estadisticas');
    expect(calculadora, findsNothing);
    expect(find.byType(InicioScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await desmontarApp(tester);
  });
}
