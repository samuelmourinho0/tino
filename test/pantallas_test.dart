import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/router.dart';
import 'package:tino/core/utils/dinero.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/periodo.dart';
import 'package:tino/features/inicio/widgets/deslizador_periodo.dart';
import 'package:tino/providers/periodo_providers.dart';

import 'ayudantes.dart';

void main() {
  setUpAll(prepararTests);

  for (final MapEntry(key: nombre, value: (tamano, margenes))
      in iphones.entries) {
    testWidgets('$nombre: las pantallas caben y se puede apuntar un gasto', (
      tester,
    ) async {
      simularPantalla(tester, tamano, margenes);
      final db = baseDatosDePrueba();
      // Un ingreso y un gasto para que el anillo y la lista tengan datos.
      await apuntar(db, TipoMovimiento.ingreso, 123456, categoriaId: 11);
      await apuntar(
        db,
        TipoMovimiento.gasto,
        4590,
        cuentaId: 2,
        categoriaId: 1,
        nota: 'Mercadona y algo más para la semana',
      );
      Future<void> esperar() => esperarEn(tester);

      await montarApp(tester, db);
      // Si algo se desborda, Flutter lanza una excepción que aparece aquí.
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Comida/Súper'), findsOneWidget);

      // Tocar el icono de Comida/Súper abre el teclado con esa categoría.
      await tester.tap(find.byTooltip('Comida/Súper'));
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text('Guardar'), findsOneWidget);

      for (final tecla in ['1', '2', 'coma', '5']) {
        await tester.tap(find.bySemanticsLabel(tecla));
        await tester.pump();
      }
      expect(find.textContaining('12,5'), findsOneWidget);

      await tester.tap(find.text('Guardar'));
      await esperar();
      expect(tester.takeException(), isNull);
      // El aviso solo aparece cuando el movimiento ya está guardado.
      expect(
        find.text('Gasto de 12,50\u00A0€ en Comida/Súper'),
        findsOneWidget,
      );
      expect(find.text('Deshacer'), findsOneWidget);

      // --- Fase 2: periodo y cuenta ---------------------------------
      final mesActual = Periodo.de(TipoPeriodo.mes);
      final mesAnterior = mesActual.anterior();

      await tester.tap(find.byTooltip('Periodo anterior'));
      await esperar();
      expect(find.text(mesAnterior.titulo()), findsOneWidget);
      await tester.tap(find.byTooltip('Periodo siguiente'));
      await esperar();
      expect(find.text(mesActual.titulo()), findsOneWidget);

      // Deslizar el anillo hacia la derecha → periodo anterior.
      await tester.drag(find.byType(DeslizadorPeriodo), const Offset(250, 0));
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text(mesAnterior.titulo()), findsOneWidget);

      // Hoja de periodos: a semana y de vuelta a mes (sigue en el mismo
      // mes). Se hace sobre un mes fijo para no depender del día en que
      // se ejecuta el test: octubre de 2026 empieza en jueves, así que su
      // primera semana cae casi entera dentro del mes (ver PENDIENTES.md,
      // «Mes → Semana → Mes»).
      final periodo = ProviderScope.containerOf(
        tester.element(find.byType(DeslizadorPeriodo)),
      ).read(periodoProvider.notifier);
      final octubre = Periodo.de(TipoPeriodo.mes, DateTime(2026, 10, 15));
      periodo.cambiar(octubre);
      await esperar();
      expect(find.text(octubre.titulo()), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Periodo:')));
      await esperar();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Semana'));
      await esperar();
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Periodo:')));
      await esperar();
      await tester.tap(find.text('Mes'));
      await esperar();
      expect(find.text(octubre.titulo()), findsOneWidget);
      // De vuelta al mes actual para el resto del test.
      periodo.cambiar(mesActual);
      await esperar();
      expect(find.text(mesActual.titulo()), findsOneWidget);

      // Filtrar por Revolut: solo queda el gasto de 45,90 €.
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Cuenta:')));
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text('Todas las cuentas'), findsOneWidget);
      await tester.tap(find.text('Revolut'));
      await esperar();
      expect(
        find.bySemanticsLabel(RegExp(r'^Ingresos 0,00.*gastos 45,90')),
        findsOneWidget,
      );
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Cuenta:')));
      await esperar();
      await tester.tap(find.text('Todas las cuentas'));
      await esperar();

      // Botón "+": sin categoría, el botón principal la pide.
      appRouter.go('/nuevo?tipo=ingreso');
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text('Elegir categoría'), findsOneWidget);

      // Lista de movimientos, por categoría y por fecha.
      appRouter.go('/movimientos');
      await esperar();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Comida/Súper'));
      await esperar();
      await tester.tap(find.text('Por fecha'));
      await esperar();
      expect(tester.takeException(), isNull);

      // --- Fase 2: editar, buscar, duplicar y borrar -----------------
      final mercadona = find.textContaining('Mercadona');
      await tester.tap(mercadona);
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text('Duplicar'), findsOneWidget);
      await tester.tap(find.text('Editar'));
      await esperar();
      expect(find.text('Guardar cambios'), findsOneWidget);
      expect(find.textContaining('45,90'), findsOneWidget);
      await tester.longPress(find.bySemanticsLabel('borrar')); // borra todo
      for (final tecla in ['5', '0']) {
        await tester.tap(find.bySemanticsLabel(tecla));
      }
      await tester.tap(find.text('Guardar cambios'));
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text('Cambios guardados'), findsOneWidget);
      expect(find.text('${signoMenos}50,00\u00A0€'), findsOneWidget);

      // Buscar "mercadona" deja solo ese movimiento.
      await tester.tap(find.byTooltip('Buscar'));
      await esperar();
      await tester.enterText(
        find.byType(CupertinoSearchTextField),
        'mercadona',
      );
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text('Nómina'), findsNothing);
      expect(mercadona, findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await esperar();
      expect(find.text('Nómina'), findsOneWidget);

      // Duplicar: se abre relleno con fecha de hoy y se guarda una copia.
      await tester.tap(mercadona);
      await esperar();
      await tester.tap(find.text('Duplicar'));
      await esperar();
      await tester.tap(find.text('Guardar'));
      await esperar();
      expect(mercadona, findsNWidgets(2));

      // Deslizar a la izquierda borra; "Deshacer" lo devuelve.
      await tester.drag(mercadona.first, const Offset(-500, 0));
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text('Movimiento borrado'), findsOneWidget);
      expect(mercadona, findsOneWidget);
      await tester.tap(find.text('Deshacer').last);
      await esperar();
      expect(mercadona, findsNWidgets(2));
      expect(tester.takeException(), isNull);

      // --- Avisos de Apple Pay (☰) ------------------------------------
      simularCanalAvisos(tester);
      appRouter.go('/avisos');
      await esperar();
      expect(tester.takeException(), isNull);
      expect(find.text('Sin decidir'), findsOneWidget);
      expect(find.text('Activar notificaciones'), findsOneWidget);
      expect(find.text('Probar aviso'), findsOneWidget);

      await desmontarApp(tester);
    }, timeout: const Timeout(Duration(seconds: 90)));
  }
}
