import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/router.dart';
import 'package:tino/core/utils/fechas.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/repositories/presupuestos_repository.dart';
import 'package:tino/data/repositories/recurrentes_repository.dart';

import 'ayudantes.dart';

/// Presupuestos y recurrentes con los ejemplos reales:
/// - Presupuestos: Comida/Súper 160 €, Ocio 160 €, Transporte 20 €,
///   Suscripciones 20 € y Ropa + Otros 40 € (este se crea desde la
///   pantalla), más un global de 400 €.
/// - Recurrentes: nómina de 500 €, dinero de los padres, Spotify y 100 € a
///   "Ahorro" justo después de cobrar, todos para hoy.
void main() {
  setUpAll(prepararTests);

  for (final MapEntry(key: nombre, value: (tamano, margenes))
      in iphones.entries) {
    testWidgets('$nombre: presupuestos y recurrentes', (tester) async {
      simularPantalla(tester, tamano, margenes);
      final db = baseDatosDePrueba();
      Future<void> esperar() => esperarEn(tester);
      void sinErrores() => expect(tester.takeException(), isNull);
      Finder etiqueta(String patron) => find.bySemanticsLabel(RegExp(patron));

      /// Arrastra la lista hacia arriba (como un dedo) hasta que se pueda
      /// tocar [objetivo]. En el SE muchas cosas quedan por debajo del
      /// borde, y las listas solo construyen lo que está cerca de verse.
      Future<void> desplazarHasta(Finder objetivo) async {
        for (
          var i = 0;
          i < 20 && objetivo.hitTestable().evaluate().isEmpty;
          i++
        ) {
          await tester.drag(
            find.byType(Scrollable).hitTestable().last,
            const Offset(0, -150),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      Future<void> tocar(Finder objetivo) async {
        await desplazarHasta(objetivo);
        await tester.tap(objetivo);
        await tester.pump();
      }

      // Los datos se preparan con tiempo real (runAsync): dentro de un
      // testWidgets el reloj es simulado y las consultas no acabarían.
      final hoy = soloDia(DateTime.now());
      await tester.runAsync(() async {
        final categorias = {
          for (final c in await db.select(db.categorias).get()) c.nombre: c.id,
        };
        final ahorro = await db
            .into(db.cuentas)
            .insert(
              CuentasCompanion.insert(
                nombre: 'Ahorro',
                icono: 'hucha',
                color: 0,
              ),
            );

        final presupuestos = PresupuestosRepository(db);
        for (final (categoria, importe) in [
          ('Comida/Súper', 16000),
          ('Ocio', 16000),
          ('Transporte', 2000),
          ('Suscripciones', 2000),
        ]) {
          await presupuestos.crear(importe, {categorias[categoria]!});
        }

        final recurrentes = RecurrentesRepository(db);
        Future<void> recurrente(
          TipoMovimiento tipo,
          int importe, {
          String? categoria,
          int? destino,
          String nota = '',
        }) => recurrentes.crear(
          RecurrentesCompanion.insert(
            tipo: tipo,
            importe: importe,
            cuentaId: 1,
            cuentaDestinoId: Value(destino),
            categoriaId: Value(
              categoria == null ? null : categorias[categoria],
            ),
            nota: Value(nota),
            frecuencia: Frecuencia.mensual,
            fechaInicio: hoy,
            proximaFecha: hoy,
          ),
        );
        await recurrente(
          TipoMovimiento.transferencia,
          10000,
          destino: ahorro,
          nota: 'Ahorro',
        );
        await recurrente(TipoMovimiento.ingreso, 50000, categoria: 'Nómina');
        await recurrente(TipoMovimiento.ingreso, 15000, categoria: 'Padres');
        await recurrente(
          TipoMovimiento.gasto,
          1099,
          categoria: 'Suscripciones',
          nota: 'Spotify',
        );
      });

      // --- Al abrir: se apuntan y sale la hoja para revisarlos ---------
      await montarApp(tester, db);
      sinErrores();
      expect(find.text('Se han apuntado 4 recurrentes'), findsOneWidget);
      expect(find.text('Nómina'), findsOneWidget);
      expect(find.text('Transferencia'), findsOneWidget);

      // Saltar Spotify este mes y deshacerlo.
      final filaSpotify = find.ancestor(
        of: find.textContaining('Spotify'),
        matching: find.byType(Row),
      );
      await tester.tap(
        find.descendant(of: filaSpotify.first, matching: find.text('Saltar')),
      );
      await esperar();
      expect(find.text('Saltado este mes'), findsOneWidget);
      expect(find.text('Se han apuntado 3 recurrentes'), findsOneWidget);
      await tester.tap(find.text('Deshacer'));
      await esperar();
      expect(find.text('Se han apuntado 4 recurrentes'), findsOneWidget);

      // Tocar la nómina abre el editor encima de la hoja; al cerrarlo, la
      // hoja sigue ahí.
      await tester.tap(find.text('Nómina'));
      await esperar();
      sinErrores();
      expect(find.text('Guardar cambios'), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar'));
      await esperar();
      expect(find.text('Se han apuntado 4 recurrentes'), findsOneWidget);

      await tester.tap(find.text('Hecho'));
      await esperar();
      sinErrores();
      expect(find.textContaining('Se han apuntado'), findsNothing);
      // Cuentan como ingresos del mes (la transferencia no).
      expect(etiqueta(r'^Ingresos 650,00.*gastos 10,99'), findsOneWidget);

      // --- Presupuesto agrupado y global, desde las pantallas ------------
      appRouter.go('/presupuestos/nuevo');
      await esperar();
      sinErrores();
      await tester.enterText(find.byType(TextField), '40');
      await tocar(etiqueta(r'^Ropa'));
      await tocar(etiqueta(r'^Otros$'));
      // Marcadas (lo que leería VoiceOver).
      for (final nombre in ['Ropa', 'Otros']) {
        expect(
          tester.getSemantics(etiqueta('^$nombre\$')),
          isSemantics(isSelected: true),
        );
      }
      await tester.tap(find.text('Guardar'));
      await esperar();
      sinErrores();
      expect(find.text('Presupuesto creado'), findsOneWidget);
      // (En el SE quedan por debajo del borde: skipOffstage false.)
      expect(find.text('Ropa + Otros', skipOffstage: false), findsOneWidget);
      // Suscripciones: 10,99 de 20 € (Spotify).
      expect(
        find.text('Quedan 9,01\u00A0€', skipOffstage: false),
        findsOneWidget,
      );

      await tester.tap(find.text('Límite para todo el mes'));
      await esperar();
      await tester.enterText(find.byType(TextField), '400');
      await tester.tap(find.text('Guardar'));
      await esperar();
      sinErrores();
      expect(find.text('Te quedan'), findsOneWidget);
      expect(find.text('389,01\u00A0€'), findsOneWidget);

      // --- Modo presupuesto en la pantalla principal --------------------
      appRouter.go('/');
      await esperar();
      await tester.tap(find.byTooltip('Modo presupuesto'));
      await esperar();
      sinErrores();
      expect(etiqueta(r'^Te quedan 389,01.*de 400,00'), findsOneWidget);
      // Cada categoría con presupuesto lleva lo que le queda.
      expect(find.text('160\u00A0€'), findsWidgets);
      expect(find.text('9\u00A0€'), findsOneWidget);

      // Un gasto de 130 € en Ocio cruza el 80 %…
      Future<void> gastar(String categoria, List<String> teclas) async {
        await tester.tap(etiqueta('^Apuntar gasto en $categoria'));
        await esperar();
        for (final tecla in teclas) {
          await tester.tap(find.bySemanticsLabel(tecla));
        }
        await tester.tap(find.text('Guardar'));
        await esperar();
        sinErrores();
      }

      await gastar('Ocio', ['1', '3', '0']);
      expect(
        find.text('Llevas el 81 % de Ocio: quedan 30,00\u00A0€'),
        findsOneWidget,
      );
      expect(find.text('30\u00A0€'), findsOneWidget);

      // …y otro de 40 € lo pasa.
      await gastar('Ocio', ['4', '0']);
      expect(find.text('Te has pasado 10,00\u00A0€ en Ocio'), findsOneWidget);
      expect(find.text('−10\u00A0€'), findsOneWidget);

      // Al salir del modo vuelve el anillo de siempre.
      await tester.tap(find.byTooltip('Modo presupuesto'));
      await esperar();
      expect(etiqueta(r'^Ingresos 650,00.*gastos 180,99'), findsOneWidget);

      // --- Repetir desde la pantalla de añadir ---------------------------
      await tester.tap(etiqueta('^Apuntar gasto en Transporte'));
      await esperar();
      await tester.tap(etiqueta('^Fecha: Hoy'));
      await esperar();
      sinErrores();
      await tester.tap(find.text('Mensual'));
      await tester.pump();
      await tester.tap(find.text('Aceptar'));
      await esperar();
      expect(etiqueta(r'^Fecha: Hoy, se repite cada mes'), findsOneWidget);
      for (final tecla in ['1', '5']) {
        await tester.tap(find.bySemanticsLabel(tecla));
      }
      await tester.tap(find.text('Guardar'));
      await esperar();
      sinErrores();
      expect(
        find.textContaining('en Transporte · se repite cada mes'),
        findsOneWidget,
      );

      // --- Lista de recurrentes ------------------------------------------
      appRouter.go('/recurrentes');
      await esperar();
      sinErrores();
      expect(find.text('AL MES, MÁS O MENOS'), findsOneWidget);
      expect(find.text('Spotify'), findsOneWidget);
      // El de Transporte recién creado ya está en la lista.
      expect(find.text('Transporte'), findsOneWidget);
      await tocar(find.text('Nómina'));
      await esperar();
      sinErrores();
      await desplazarHasta(find.text('Cada mes, el día ${hoy.day}'));
      expect(find.text('Cada mes, el día ${hoy.day}'), findsOneWidget);
      await desplazarHasta(find.textContaining('Saltar la del'));
      expect(find.textContaining('Saltar la del'), findsOneWidget);

      await desmontarApp(tester);
    }, timeout: const Timeout(Duration(seconds: 90)));
  }
}
