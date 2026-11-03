import 'package:flutter/material.dart';

import '../core/theme/colores_tino.dart';
import '../data/models/estado_presupuestos.dart';

/// Color de cada nivel: verde si vas bien, ámbar desde el 80 % y rojo al
/// pasarte.
Color colorNivel(BuildContext context, NivelPresupuesto nivel) {
  final colores = context.colores;
  return switch (nivel) {
    NivelPresupuesto.bien => colores.ingreso,
    NivelPresupuesto.aviso => colores.aviso,
    NivelPresupuesto.superado => colores.gasto,
  };
}

/// Icono de cada nivel. Además del color, la forma también cambia (para
/// quien no distinga bien el ámbar del rojo).
IconData iconoNivel(NivelPresupuesto nivel) => switch (nivel) {
  NivelPresupuesto.bien => Icons.check_circle_rounded,
  NivelPresupuesto.aviso => Icons.warning_rounded,
  NivelPresupuesto.superado => Icons.error_rounded,
};

/// Barra horizontal de lo gastado frente al límite.
///
/// Se rellena con una animación al aparecer o cambiar, y lleva una marca
/// fina en el 80 % para ver cuánto falta para el aviso.
class BarraPresupuesto extends StatelessWidget {
  const BarraPresupuesto({super.key, required this.estado, this.alto = 8});

  final EstadoPresupuesto estado;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final color = colorNivel(context, estado.nivel);
    final radio = BorderRadius.circular(alto / 2);

    // Todo el ancho: si no, la barra mediría solo lo que ocupa la parte
    // rellena y no se vería la pista gris.
    return SizedBox(
      height: alto,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, restricciones) {
          final ancho = restricciones.maxWidth;
          return Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colores.pista,
                    borderRadius: radio,
                  ),
                ),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: estado.proporcion.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, valor, _) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: ancho * valor,
                  decoration: BoxDecoration(color: color, borderRadius: radio),
                ),
              ),
              Positioned(
                left: ancho * 0.8 - 1,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 2,
                  color: colores.tarjeta.withValues(alpha: 0.9),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
