import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/router.dart';
import 'package:tino/core/theme/colores_tino.dart';
import 'package:tino/core/utils/dinero.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/features/movimientos/widgets/fila_movimiento.dart';

import 'ayudantes.dart';

/// El ejemplo en pantalla: nómina de 500 € en ABANCA y 100 € de ABANCA a
/// Revolut, este mes. Con una cuenta filtrada, la transferencia entra o
/// sale de ella; con todas, no cuenta.
void main() {
  setUpAll(prepararTests);

  const colores = ColoresTino.claro;
  Finder etiqueta(String patron) => find.bySemanticsLabel(RegExp(patron));
  String euros(String texto) => '$texto\u00A0€';

  /// La fila de un movimiento con ese importe (no los totales de arriba).
  Finder enFila(String texto) => find.descendant(
    of: find.byType(FilaMovimiento),
    matching: find.text(texto),
  );
  Color? colorDe(WidgetTester tester, Finder texto) =>
      tester.widget<Text>(texto).style?.color;

  for (final MapEntry(key: nombre, value: (tamano, margenes))
      in iphones.entries) {
    testWidgets('$nombre: transferencias con y sin filtro de cuenta', (
      tester,
    ) async {
      simularPantalla(tester, tamano, margenes);
      final db = baseDatosDePrueba();
      await tester.runAsync(() async {
        final nomina = (await db.select(db.categorias).get()).firstWhere(
          (c) => c.nombre == 'Nómina',
        );
        await apuntar(
          db,
          TipoMovimiento.ingreso,
          50000,
          categoriaId: nomina.id,
        );
        await apuntar(db, TipoMovimiento.transferencia, 10000, destinoId: 2);
      });
      await montarApp(tester, db);
      Future<void> esperar() => esperarEn(tester);
      void sinErrores() => expect(tester.takeException(), isNull);

      Future<void> filtrar(String cuenta) async {
        appRouter.go('/');
        await esperar();
        await tester.tap(etiqueta(r'^Cuenta:'));
        await esperar();
        await tester.tap(find.text(cuenta).last);
        await esperar();
        sinErrores();
      }

      Future<void> abrirMovimientosPorFecha() async {
        await tester.tap(etiqueta(r'^Saldo del periodo'));
        await esperar();
        await tester.tap(find.text('Por fecha'));
        await esperar();
        sinErrores();
      }

      /// Secciones del anillo con valor (color → céntimos).
      Map<Color, double> tramos() => {
        for (final s
            in tester.widget<PieChart>(find.byType(PieChart)).data.sections)
          if (s.value > 0) s.color: s.value,
      };

      // --- Todas las cuentas: la transferencia no cuenta ---------------
      sinErrores();
      expect(
        etiqueta(r'^Ingresos 500,00.€, gastos 0,00.€\. Ver movimientos$'),
        findsOneWidget,
      );
      expect(etiqueta(r'^Saldo del periodo: 500,00.€'), findsOneWidget);
      expect(tramos(), isEmpty);

      await abrirMovimientosPorFecha();
      expect(find.text(euros('+500,00')), findsWidgets); // saldo y día
      // Sin signo, en el color de las transferencias y con las dos cuentas.
      expect(enFila(euros('100,00')), findsOneWidget);
      expect(colorDe(tester, enFila(euros('100,00'))), colores.transferencia);
      expect(find.text('ABANCA → Revolut'), findsOneWidget);

      // --- ABANCA: sale → gasto ----------------------------------------
      await filtrar('ABANCA');
      expect(
        etiqueta(
          r'^Ingresos 500,00.€, gastos 100,00.€, de ellos 100,00.€ en '
          r'transferencias\. Ver movimientos$',
        ),
        findsOneWidget,
      );
      expect(etiqueta(r'^Saldo del periodo: 400,00.€'), findsOneWidget);
      // Un tramo propio, en gris, y ninguna categoría pintada.
      expect(tramos(), {colores.neutro: 10000});

      await abrirMovimientosPorFecha();
      expect(find.text(euros('500,00')), findsOneWidget); // ingresos
      expect(find.text(euros('100,00')), findsOneWidget); // gastos
      expect(find.text(euros('+400,00')), findsNWidgets(2)); // saldo y día
      final sale = enFila(euros('${signoMenos}100,00'));
      expect(sale, findsOneWidget);
      expect(colorDe(tester, sale), colores.gasto);
      expect(find.text('A Revolut'), findsOneWidget);

      // Por categoría sigue agrupada como "Transferencias", con su neto.
      await tester.tap(find.text('Por categoría'));
      await esperar();
      expect(find.text('Transferencias'), findsOneWidget);
      expect(find.text(euros('${signoMenos}100,00')), findsOneWidget);
      await tester.tap(find.text('Transferencias'));
      await esperar();
      sinErrores();
      expect(find.text('A Revolut'), findsOneWidget);
      expect(find.text(euros('${signoMenos}100,00')), findsNWidgets(2));

      // Estadísticas: mismos totales y la fila "Transferencias".
      appRouter.go('/estadisticas');
      await esperar();
      sinErrores();
      expect(find.text(euros('+400,00')), findsOneWidget); // balance
      await tester.dragUntilVisible(
        find.text('Transferencias'),
        find.byType(Scrollable).first,
        const Offset(0, -150),
      );
      await esperar();
      sinErrores();
      expect(
        etiqueta(r'^Transferencias: 100,00.€, 100 por ciento del gasto'),
        findsOneWidget,
      );

      // --- Revolut: entra → ingreso ------------------------------------
      await filtrar('Revolut');
      expect(
        etiqueta(r'^Ingresos 100,00.€, gastos 0,00.€\. Ver movimientos$'),
        findsOneWidget,
      );
      expect(etiqueta(r'^Saldo del periodo: 100,00.€'), findsOneWidget);
      expect(tramos(), isEmpty);

      await abrirMovimientosPorFecha();
      final entra = enFila(euros('+100,00'));
      expect(entra, findsOneWidget);
      expect(colorDe(tester, entra), colores.ingreso);
      expect(find.text('Desde ABANCA'), findsOneWidget);

      await desmontarApp(tester);
    }, timeout: const Timeout(Duration(seconds: 90)));
  }
}
