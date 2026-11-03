import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tino/app.dart';
import 'package:tino/core/router.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/providers/datos_providers.dart';

// Utilidades comunes de los tests de pantallas.

/// Pantallas de iPhone en puntos, con sus márgenes seguros
/// (isla dinámica / notch arriba, barra de inicio abajo).
const iphones = {
  'iPhone SE': (Size(375, 667), EdgeInsets.only(top: 20)),
  'iPhone 13 mini': (Size(375, 812), EdgeInsets.only(top: 50, bottom: 34)),
  'iPhone 17 Pro Max': (Size(440, 956), EdgeInsets.only(top: 62, bottom: 34)),
};

Future<void> prepararTests() async {
  await initializeDateFormatting('es_ES');
  // Cada test crea su propia base de datos en memoria; es intencionado.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
}

/// Simula la pantalla del iPhone (los tests trabajan en píxeles).
void simularPantalla(WidgetTester tester, Size tamano, EdgeInsets margenes) {
  const escala = 3.0;
  tester.view.devicePixelRatio = escala;
  tester.view.physicalSize = tamano * escala;
  tester.view.padding = FakeViewPadding(
    top: margenes.top * escala,
    bottom: margenes.bottom * escala,
  );
  addTearDown(tester.view.reset);
}

/// Base de datos en memoria con los datos por defecto. Se cierra sola al
/// acabar el test.
AppDatabase baseDatosDePrueba() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

/// Monta TINO con [db] en la pantalla principal.
Future<void> montarApp(WidgetTester tester, AppDatabase db) async {
  appRouter.go('/');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [baseDatosProvider.overrideWithValue(db)],
      child: const TinoApp(),
    ),
  );
  await esperarEn(tester);
}

/// Deja pasar un segundo de animaciones y consultas.
Future<void> esperarEn(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Desmonta la app antes de que se cierre la base de datos.
Future<void> desmontarApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

/// Apunta un movimiento directamente en la base de datos.
Future<void> apuntar(
  AppDatabase db,
  TipoMovimiento tipo,
  int importe, {
  int cuentaId = 1,
  int? categoriaId,
  int? destinoId,
  String nota = '',
  DateTime? fecha,
}) => db
    .into(db.movimientos)
    .insert(
      MovimientosCompanion.insert(
        tipo: tipo,
        importe: importe,
        cuentaId: cuentaId,
        categoriaId: Value(categoriaId),
        cuentaDestinoId: Value(destinoId),
        fecha: fecha ?? DateTime.now(),
        nota: Value(nota),
      ),
    );
