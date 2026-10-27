import 'package:flutter/material.dart';

import '../core/constants/iconos.dart';

/// Icono de categoría o cuenta dentro de un círculo de su color.
///
/// Con [relleno] el círculo es del color y el icono blanco; sin él, el
/// círculo es un tono suave del color y el icono va en color.
class IconoCircular extends StatelessWidget {
  const IconoCircular({
    super.key,
    required this.icono,
    required this.color,
    this.tamano = 40,
    this.relleno = false,
  });

  /// Clave del catálogo de iconos.
  final String icono;
  final Color color;
  final double tamano;
  final bool relleno;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: relleno ? color : color.withValues(alpha: 0.15),
      ),
      child: Icon(
        iconoDe(icono),
        size: tamano * 0.52,
        color: relleno ? Colors.white : color,
      ),
    );
  }
}
