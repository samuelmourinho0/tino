import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tino/app.dart';
import 'package:tino/core/router.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/providers/datos_providers.dart';

/// Pantallas de iPhone en puntos, con sus márgenes seguros
/// (isla dinámica / notch arriba, barra de inicio abajo).
const _iphones = {
  'iPhone SE': (Size(375, 667), EdgeInsets.only(top: 20)),
  'iPhone 13 mini': (Size(375, 812), EdgeInsets.only(top: 50, bottom: 34)),
  'iPhone 17 Pro Max': (Size(440, 956), EdgeInsets.only(top: 62, bottom: 34)),
};

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
    // Cada test crea su propia base de datos en memoria; es intencionado.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  for (final MapEntry(key: nombre, value: (tamano, margenes))
      in _iphones.entries) {
    testWidgets('$nombre: las pantallas caben y se puede apuntar un gasto', (
      tester,
    ) async {
      // Simula la pantalla del iPhone (los tests trabajan en píxeles).
      const escala = 3.0;
      tester.view.devicePixelRatio = escala;
      tester.view.physicalSize = tamano * escala;
      tester.view.padding = FakeViewPadding(
        top: margenes.top * escala,
        bottom: margenes.bottom * escala,
      );
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      // Un ingreso y un gasto para que el anillo y la lista tengan datos.
      final hoy = DateTime.now();
      await db
          .into(db.movimientos)
          .insert(
            MovimientosCompanion.insert(
              tipo: TipoMovimiento.ingreso,
              importe: 123456,
              cuentaId: 1,
              categoriaId: const Value(11),
              fecha: hoy,
            ),
          );
      await db
          .into(db.movimientos)
          .insert(
            MovimientosCompanion.insert(
              tipo: TipoMovimiento.gasto,
              importe: 4590,
              cuentaId: 2,
              categoriaId: const Value(1),
              fecha: hoy,
              nota: const Value('Mercadona y algo más para la semana'),
            ),
          );

      Future<void> esperar() async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      appRouter.go('/');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [baseDatosProvider.overrideWithValue(db)],
          child: const TinoApp(),
        ),
      );
      await esperar();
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

      // Desmontar antes de cerrar la base de datos.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }, timeout: const Timeout(Duration(seconds: 60)));
  }
}
