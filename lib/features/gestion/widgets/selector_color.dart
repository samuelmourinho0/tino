import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/paleta.dart';
import '../../../widgets/pulsable.dart';

/// Muestras de color de la paleta. Calcula cuántas caben por fila para que
/// ocupen todo el ancho, sea cual sea la pantalla.
class SelectorColor extends StatelessWidget {
  const SelectorColor({
    super.key,
    required this.seleccionado,
    required this.onCambiar,
  });

  final int seleccionado;
  final ValueChanged<int> onCambiar;

  @override
  Widget build(BuildContext context) {
    const separacion = 10.0;
    const tamanoMinimo = 44.0;
    return LayoutBuilder(
      builder: (context, restricciones) {
        final ancho = restricciones.maxWidth;
        final columnas = math.max(
          1,
          ((ancho + separacion) / (tamanoMinimo + separacion)).floor(),
        );
        final tamano = (ancho - separacion * (columnas - 1)) / columnas;
        return Wrap(
          spacing: separacion,
          runSpacing: separacion,
          children: [
            for (final color in Paleta.todos)
              _Muestra(
                color: color,
                tamano: tamano,
                seleccionada: color == seleccionado,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onCambiar(color);
                },
              ),
          ],
        );
      },
    );
  }
}

class _Muestra extends StatelessWidget {
  const _Muestra({
    required this.color,
    required this.tamano,
    required this.seleccionada,
    required this.onTap,
  });

  final int color;
  final double tamano;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: seleccionada,
      label: Paleta.nombres[color] ?? 'Color',
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        escala: 0.88,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: tamano,
          height: tamano,
          decoration: BoxDecoration(
            color: Color(color),
            shape: BoxShape.circle,
            border: Border.all(
              color: seleccionada
                  ? Theme.of(context).colorScheme.onSurface
                  : Colors.transparent,
              width: 3,
            ),
          ),
          child: AnimatedScale(
            duration: const Duration(milliseconds: 200),
            scale: seleccionada ? 1 : 0,
            child: const Icon(Icons.check_rounded, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
