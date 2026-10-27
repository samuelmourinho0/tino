import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/router.dart';
import 'package:tino/features/gestion/editar_cuenta_screen.dart';

import 'ayudantes.dart';

void main() {
  setUpAll(prepararTests);

  for (final MapEntry(key: nombre, value: (tamano, margenes))
      in iphones.entries) {
    testWidgets('$nombre: transferencias y gestión de cuentas y categorías', (
      tester,
    ) async {
      simularPantalla(tester, tamano, margenes);
      final db = baseDatosDePrueba();
      Future<void> esperar() => esperarEn(tester);
      void sinErrores() => expect(tester.takeException(), isNull);
      Finder etiqueta(String patron) => find.bySemanticsLabel(RegExp(patron));

      /// Arrastra el formulario hacia arriba (como un dedo) hasta que
      /// [objetivo] se pueda tocar, y lo toca. Las listas solo construyen lo
      /// que se ve, así que al principio algunos elementos aún no existen.
      Future<void> tocarConScroll(Finder objetivo) async {
        // La lista del formulario abierto (la pantalla de debajo también
        // tiene una).
        final lista = find
            .descendant(
              of: find.byType(EditarCuentaScreen),
              matching: find.byType(Scrollable),
            )
            .first;
        for (
          var i = 0;
          i < 30 && objetivo.hitTestable().evaluate().isEmpty;
          i++
        ) {
          await tester.drag(lista, const Offset(0, -150));
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.tap(objetivo);
        await tester.pump();
      }

      await montarApp(tester, db);

      // --- Transferencia desde el menú -------------------------------
      await tester.tap(find.byTooltip('Menú'));
      await esperar();
      sinErrores();
      await tester.tap(find.text('Nueva transferencia'));
      await esperar();
      sinErrores();
      expect(etiqueta(r'^Desde: ABANCA'), findsOneWidget);
      expect(etiqueta(r'^A: Revolut'), findsOneWidget);

      // Intercambiar y volver a dejarlas como estaban.
      await tester.tap(find.byTooltip('Intercambiar cuentas'));
      await tester.pump();
      expect(etiqueta(r'^Desde: Revolut'), findsOneWidget);
      await tester.tap(find.byTooltip('Intercambiar cuentas'));
      await tester.pump();

      for (final tecla in ['5', '0']) {
        await tester.tap(find.bySemanticsLabel(tecla));
      }
      await tester.tap(find.text('Transferir'));
      await esperar();
      sinErrores();
      expect(
        find.text('Transferencia de 50,00 € de ABANCA a Revolut'),
        findsOneWidget,
      );
      // No cuenta como gasto ni como ingreso.
      expect(etiqueta(r'^Ingresos 0,00.*gastos 0,00'), findsOneWidget);

      // En la lista aparece como transferencia y se edita en modo
      // transferencia.
      appRouter.go('/movimientos');
      await esperar();
      expect(find.text('Transferencias'), findsOneWidget);
      await tester.tap(find.text('Por fecha'));
      await esperar();
      await tester.tap(find.text('Transferencia'));
      await esperar();
      await tester.tap(find.text('Editar'));
      await esperar();
      sinErrores();
      expect(find.text('Guardar cambios'), findsOneWidget);
      expect(etiqueta(r'^A: Revolut'), findsOneWidget);

      // --- Cuentas ----------------------------------------------------
      appRouter.go('/cuentas');
      await esperar();
      sinErrores();
      expect(find.text('Saldo total'), findsOneWidget);
      await tester.tap(find.byTooltip('Nueva cuenta'));
      await esperar();
      sinErrores();

      // Un nombre repetido no se acepta.
      await tester.enterText(find.byType(TextField).first, 'abanca');
      await tester.tap(find.text('Guardar'));
      await esperar();
      expect(find.text('Ya tienes una cuenta con ese nombre'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Hucha');
      await tester.enterText(find.byType(TextField).at(1), '1.250,50');
      await tocarConScroll(find.byType(Switch));
      await tocarConScroll(find.bySemanticsLabel('Rosa'));
      await tocarConScroll(find.bySemanticsLabel('hucha'));
      sinErrores();
      await tester.tap(find.text('Guardar'));
      await esperar();
      sinErrores();
      expect(find.text('Hucha'), findsOneWidget);
      expect(find.text('1.250,50 €'), findsOneWidget);
      expect(find.text('No suma en el saldo total'), findsOneWidget);

      // Archivarla la manda a "Archivadas".
      await tester.tap(find.text('Hucha'));
      await esperar();
      await tocarConScroll(find.text('Archivar cuenta'));
      await esperar();
      sinErrores();
      expect(find.text('ARCHIVADAS'), findsOneWidget);
      expect(find.text('Recuperar'), findsOneWidget);

      // --- Categorías -------------------------------------------------
      appRouter.go('/categorias');
      await esperar();
      sinErrores();
      await tester.tap(find.byTooltip('Nueva categoría'));
      await esperar();
      sinErrores();
      await tester.enterText(find.byType(TextField).first, 'Gimnasio');
      await tester.tap(find.text('Guardar'));
      await esperar();
      sinErrores();
      // (En el SE la fila nueva queda fuera de la pantalla, así que se
      // comprueba el aviso y luego el anillo.)
      expect(find.text('Categoría creada'), findsOneWidget);

      // La categoría nueva aparece alrededor del anillo.
      appRouter.go('/');
      await esperar();
      sinErrores();
      expect(find.byTooltip('Gimnasio'), findsOneWidget);

      await desmontarApp(tester);
    }, timeout: const Timeout(Duration(seconds: 90)));
  }
}
