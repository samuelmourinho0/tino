import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tino/app.dart';
import 'package:tino/core/avisos_pago.dart';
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

/// Hace de código Swift de los avisos de Apple Pay (canal "tino/avisos").
/// Devuelve la lista de métodos que Dart va llamando.
///
/// [permiso] es lo que responde a estadoPermiso; pedirPermiso lo cambia a
/// [trasPedir]. [pendiente] es el aviso tocado con la app cerrada, que se
/// entrega una sola vez, como en Swift.
List<String> simularCanalAvisos(
  WidgetTester tester, {
  String permiso = 'sinDecidir',
  String trasPedir = 'activado',
  Map<String, String>? pendiente,
}) {
  final llamadas = <String>[];
  var estado = permiso;
  var porEntregar = pendiente;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    AvisosPago.canal,
    (llamada) async {
      llamadas.add(llamada.method);
      switch (llamada.method) {
        case 'estadoPermiso':
          return estado;
        case 'pedirPermiso':
          return estado = trasPedir;
        case 'probarAviso':
          return estado == 'activado';
        case 'obtenerPendiente':
          final aviso = porEntregar;
          porEntregar = null;
          return aviso;
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      AvisosPago.canal,
      null,
    ),
  );
  return llamadas;
}

/// Hace lo mismo que Swift al tocar un aviso con la app abierta: llama a
/// "abrirAviso" en Dart.
Future<void> tocarAviso(WidgetTester tester, String id, String url) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    AvisosPago.canal.name,
    AvisosPago.canal.codec.encodeMethodCall(
      MethodCall('abrirAviso', {'id': id, 'url': url}),
    ),
    (_) {},
  );
  await esperarEn(tester);
}
