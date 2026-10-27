import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'colores_tino.dart';

/// Temas claro y oscuro de TINO.
///
/// Se usa Material 3 como base, pero con detalles de iOS: sin el efecto de
/// "onda" al pulsar (en su lugar los botones se encogen un poco) y con las
/// transiciones de pantalla de iOS (deslizar desde el borde para volver).
abstract final class TemaTino {
  static ThemeData claro() => _crear(Brightness.light, ColoresTino.claro);
  static ThemeData oscuro() => _crear(Brightness.dark, ColoresTino.oscuro);

  static ThemeData _crear(Brightness brillo, ColoresTino colores) {
    final oscuro = brillo == Brightness.dark;
    final esquema = ColorScheme.fromSeed(
      seedColor: ColoresTino.marca,
      brightness: brillo,
      primary: oscuro ? const Color(0xFF9B9BFF) : ColoresTino.marca,
      error: colores.gasto,
      surface: colores.fondo,
    );

    final base = ThemeData(colorScheme: esquema, brightness: brillo);
    final textos = base.textTheme.apply(
      bodyColor: esquema.onSurface,
      displayColor: esquema.onSurface,
    );

    return base.copyWith(
      scaffoldBackgroundColor: colores.fondo,
      textTheme: textos,
      splashFactory: NoSplash.splashFactory,
      highlightColor: esquema.onSurface.withValues(alpha: 0.05),
      extensions: [colores],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.iOS: CupertinoPageTransitionsBuilder()},
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colores.fondo,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textos.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colores.tarjeta,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colores.borde,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        actionTextColor: oscuro ? ColoresTino.marca : const Color(0xFFB9B9FF),
      ),
      dividerTheme: DividerThemeData(color: colores.borde, space: 1),
      // Para que el selector de fecha de estilo iOS use nuestros colores.
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brillo,
        primaryColor: esquema.primary,
      ),
    );
  }
}
