import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';

Future<void> main() async {
  // Necesario antes de usar plugins o servicios del sistema en main().
  WidgetsFlutterBinding.ensureInitialized();

  // Formatos de fecha en español ("lunes, 20 de octubre").
  Intl.defaultLocale = 'es_ES';
  await initializeDateFormatting('es_ES');

  // TINO solo funciona en vertical.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // ProviderScope es donde viven todos los providers de Riverpod.
  runApp(const ProviderScope(child: TinoApp()));
}
