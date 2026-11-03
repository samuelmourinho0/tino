import 'package:flutter/material.dart';

/// Colores propios de TINO que no encajan en el ColorScheme de Material
/// (gasto, ingreso, la pista del anillo…).
///
/// Es una ThemeExtension: va dentro del ThemeData, así que cambia sola entre
/// modo claro y oscuro. Se usa con `context.colores.gasto`.
@immutable
class ColoresTino extends ThemeExtension<ColoresTino> {
  const ColoresTino({
    required this.fondo,
    required this.tarjeta,
    required this.borde,
    required this.pista,
    required this.textoSuave,
    required this.gasto,
    required this.ingreso,
    required this.transferencia,
    required this.neutro,
    required this.aviso,
  });

  /// Color de marca de TINO (índigo).
  static const marca = Color(0xFF5B5BD6);

  static const claro = ColoresTino(
    fondo: Color(0xFFF4F5F9),
    tarjeta: Color(0xFFFFFFFF),
    borde: Color(0xFFE3E5EC),
    pista: Color(0xFFE7E9F0),
    textoSuave: Color(0xFF6B7080),
    gasto: Color(0xFFE5484D),
    ingreso: Color(0xFF239A62),
    transferencia: marca,
    neutro: Color(0xFFA0A6B2),
    aviso: Color(0xFFD98200),
  );

  static const oscuro = ColoresTino(
    fondo: Color(0xFF0E1014),
    tarjeta: Color(0xFF1A1D23),
    borde: Color(0xFF2A2E36),
    pista: Color(0xFF242830),
    textoSuave: Color(0xFF9CA1AE),
    gasto: Color(0xFFFF6B6F),
    ingreso: Color(0xFF3DD68C),
    transferencia: Color(0xFF9B9BFF),
    neutro: Color(0xFFB9BEC8),
    aviso: Color(0xFFFFB224),
  );

  final Color fondo;
  final Color tarjeta;
  final Color borde;

  /// Fondo del anillo cuando aún no hay gastos.
  final Color pista;
  final Color textoSuave;
  final Color gasto;
  final Color ingreso;
  final Color transferencia;

  /// Gris claro para lo que no es de ninguna categoría (las transferencias
  /// que salen de una cuenta, en el anillo y en estadísticas). Más claro
  /// que el gris pizarra de la paleta, para no confundirlo con "Otros".
  final Color neutro;

  /// Presupuesto al 80 % o más (ámbar). Pasarse usa [gasto] (rojo).
  final Color aviso;

  @override
  ColoresTino copyWith({
    Color? fondo,
    Color? tarjeta,
    Color? borde,
    Color? pista,
    Color? textoSuave,
    Color? gasto,
    Color? ingreso,
    Color? transferencia,
    Color? neutro,
    Color? aviso,
  }) => ColoresTino(
    fondo: fondo ?? this.fondo,
    tarjeta: tarjeta ?? this.tarjeta,
    borde: borde ?? this.borde,
    pista: pista ?? this.pista,
    textoSuave: textoSuave ?? this.textoSuave,
    gasto: gasto ?? this.gasto,
    ingreso: ingreso ?? this.ingreso,
    transferencia: transferencia ?? this.transferencia,
    neutro: neutro ?? this.neutro,
    aviso: aviso ?? this.aviso,
  );

  /// Mezcla dos juegos de colores; Flutter lo usa para animar el cambio
  /// entre modo claro y oscuro.
  @override
  ColoresTino lerp(ColoresTino? other, double t) {
    if (other == null) return this;
    return ColoresTino(
      fondo: Color.lerp(fondo, other.fondo, t)!,
      tarjeta: Color.lerp(tarjeta, other.tarjeta, t)!,
      borde: Color.lerp(borde, other.borde, t)!,
      pista: Color.lerp(pista, other.pista, t)!,
      textoSuave: Color.lerp(textoSuave, other.textoSuave, t)!,
      gasto: Color.lerp(gasto, other.gasto, t)!,
      ingreso: Color.lerp(ingreso, other.ingreso, t)!,
      transferencia: Color.lerp(transferencia, other.transferencia, t)!,
      neutro: Color.lerp(neutro, other.neutro, t)!,
      aviso: Color.lerp(aviso, other.aviso, t)!,
    );
  }
}

/// Atajo: `context.colores` en vez de
/// `Theme.of(context).extension<ColoresTino>()!`.
extension ColoresTinoContext on BuildContext {
  ColoresTino get colores => Theme.of(this).extension<ColoresTino>()!;
}
