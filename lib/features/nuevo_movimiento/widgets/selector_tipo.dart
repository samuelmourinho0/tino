import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../data/database/app_database.dart';

/// Interruptor Gasto | Ingreso con una "píldora" de color que se desliza.
class SelectorTipo extends StatelessWidget {
  const SelectorTipo({super.key, required this.tipo, required this.onCambiar});

  final TipoMovimiento tipo;
  final ValueChanged<TipoMovimiento> onCambiar;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final esGasto = tipo == TipoMovimiento.gasto;
    // Ancho relativo a la pantalla, con un tope para pantallas grandes.
    final ancho = (MediaQuery.sizeOf(context).width * 0.56).clamp(180.0, 260.0);

    Widget opcion(String texto, TipoMovimiento valor) {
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
            child: Center(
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
      );
    }

    return Container(
      width: ancho,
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
            alignment: esGasto ? Alignment.centerLeft : Alignment.centerRight,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                decoration: BoxDecoration(
                  color: esGasto ? colores.gasto : colores.ingreso,
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
          ),
          Row(
            children: [
              opcion('Gasto', TipoMovimiento.gasto),
              opcion('Ingreso', TipoMovimiento.ingreso),
            ],
          ),
        ],
      ),
    );
  }
}
