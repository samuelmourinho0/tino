import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../data/database/app_database.dart';

/// Interruptor Gasto | Ingreso | Transferencia con una "píldora" de color
/// que se desliza hasta la opción elegida.
class SelectorTipo extends StatelessWidget {
  const SelectorTipo({super.key, required this.tipo, required this.onCambiar});

  final TipoMovimiento tipo;
  final ValueChanged<TipoMovimiento> onCambiar;

  static const _opciones = [
    (TipoMovimiento.gasto, 'Gasto'),
    (TipoMovimiento.ingreso, 'Ingreso'),
    (TipoMovimiento.transferencia, 'Transferencia'),
  ];

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final indice = _opciones.indexWhere((o) => o.$1 == tipo);
    final colorTipo = switch (tipo) {
      TipoMovimiento.gasto => colores.gasto,
      TipoMovimiento.ingreso => colores.ingreso,
      TipoMovimiento.transferencia => colores.transferencia,
    };

    Widget opcion(TipoMovimiento valor, String texto) {
      final seleccionada = tipo == valor;
      return Expanded(
        child: Semantics(
          button: true,
          selected: seleccionada,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (seleccionada) return;
              HapticFeedback.selectionClick();
              onCambiar(valor);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Center(
                // "Transferencia" se encoge un poco si no cabe (13 mini).
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: seleccionada ? Colors.white : colores.textoSuave,
                    ),
                    child: Text(texto, maxLines: 1),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, restricciones) => Container(
        // Todo el ancho disponible, con un tope para pantallas grandes.
        width: restricciones.maxWidth.clamp(0.0, 320.0),
        height: 40,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colores.tarjeta,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colores.borde),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              // x = −1 (izquierda), 0 (centro) o 1 (derecha).
              alignment: Alignment(indice - 1.0, 0),
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              child: FractionallySizedBox(
                widthFactor: 1 / _opciones.length,
                heightFactor: 1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  decoration: BoxDecoration(
                    color: colorTipo,
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final (valor, texto) in _opciones) opcion(valor, texto),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
