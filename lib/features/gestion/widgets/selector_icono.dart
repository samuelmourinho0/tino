import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/iconos.dart';
import '../../../core/theme/colores_tino.dart';
import '../../../widgets/pulsable.dart';

/// Rejilla con todos los iconos del catálogo. El elegido se rellena con el
/// color de la cuenta o categoría, para ver cómo quedará.
class SelectorIcono extends StatelessWidget {
  const SelectorIcono({
    super.key,
    required this.seleccionado,
    required this.color,
    required this.onCambiar,
  });

  /// Clave del catálogo.
  final String seleccionado;
  final Color color;
  final ValueChanged<String> onCambiar;

  @override
  Widget build(BuildContext context) {
    const separacion = 8.0;
    const tamanoMinimo = 48.0;
    return LayoutBuilder(
      builder: (context, restricciones) {
        final columnas = math.max(
          1,
          ((restricciones.maxWidth + separacion) / (tamanoMinimo + separacion))
              .floor(),
        );
        // Va dentro de una lista que ya hace scroll: shrinkWrap + sin scroll
        // propio para que la rejilla mida justo lo que ocupa.
        return GridView.count(
          crossAxisCount: columnas,
          mainAxisSpacing: separacion,
          crossAxisSpacing: separacion,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final MapEntry(key: clave, value: icono)
                in catalogoIconos.entries)
              _OpcionIcono(
                icono: icono,
                etiqueta: clave.replaceAll('_', ' '),
                color: color,
                seleccionado: clave == seleccionado,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onCambiar(clave);
                },
              ),
          ],
        );
      },
    );
  }
}

class _OpcionIcono extends StatelessWidget {
  const _OpcionIcono({
    required this.icono,
    required this.etiqueta,
    required this.color,
    required this.seleccionado,
    required this.onTap,
  });

  final IconData icono;
  final String etiqueta;
  final Color color;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: seleccionado,
      label: etiqueta,
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        escala: 0.86,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: seleccionado ? color : context.colores.fondo,
          ),
          child: Icon(
            icono,
            color: seleccionado ? Colors.white : context.colores.textoSuave,
          ),
        ),
      ),
    );
  }
}
