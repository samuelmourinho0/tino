import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/router.dart';
import 'core/theme/tema_tino.dart';

/// Widget raíz: temas, idioma y navegación.
class TinoApp extends StatelessWidget {
  const TinoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TINO',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,

      // Modo claro u oscuro según el ajuste del iPhone.
      theme: TemaTino.claro(),
      darkTheme: TemaTino.oscuro(),
      themeMode: ThemeMode.system,

      // Todo en español de España: textos de Flutter (botones, selector de
      // fecha…) y semana empezando en lunes.
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,

      // Respeta el tamaño de letra del sistema, pero con un tope para que
      // en pantallas pequeñas no se rompa el diseño.
      builder: (context, child) =>
          MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!),
    );
  }
}
