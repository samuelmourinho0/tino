import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';

/// Muestra lo que se va escribiendo en la calculadora y, si hay una
/// operación, el resultado debajo ("= 15,70 €").
///
/// Su estado público ([VisorImporteState.agitar]) permite sacudirlo cuando
/// se intenta guardar un importe no válido.
class VisorImporte extends StatefulWidget {
  const VisorImporte({
    super.key,
    required this.expresion,
    required this.resultado,
    required this.mostrarResultado,
  });

  /// Texto tal cual se ha tecleado ("12,50 + 3,2"). Vacío al empezar.
  final String expresion;

  /// Resultado en céntimos, o null si no se puede calcular.
  final int? resultado;
  final bool mostrarResultado;

  @override
  State<VisorImporte> createState() => VisorImporteState();
}

class VisorImporteState extends State<VisorImporte>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sacudida = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  /// Sacude el número de lado a lado (como al fallar el código en iOS).
  void agitar() => _sacudida.forward(from: 0);

  @override
  void dispose() {
    _sacudida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final vacio = widget.expresion.isEmpty;

    return LayoutBuilder(
      builder: (context, restricciones) {
        // El tamaño de letra depende del alto disponible.
        final tamano = (restricciones.maxHeight * 0.42).clamp(34.0, 60.0);
        final estiloNumero = TextStyle(
          fontSize: tamano,
          fontWeight: FontWeight.w600,
          height: 1.1,
          color: vacio ? colores.textoSuave : null,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

        return AnimatedBuilder(
          animation: _sacudida,
          builder: (context, hijo) {
            final t = _sacudida.value;
            final desplazamiento = math.sin(t * math.pi * 6) * 12 * (1 - t);
            return Transform.translate(
              offset: Offset(desplazamiento, 0),
              child: hijo,
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // FittedBox reduce el texto si la operación es muy larga, en
              // lugar de cortarla.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text.rich(
                  TextSpan(
                    text: vacio ? '0' : widget.expresion,
                    children: [
                      if (!widget.mostrarResultado)
                        TextSpan(
                          text: ' €',
                          style: TextStyle(
                            fontSize: tamano * 0.6,
                            color: colores.textoSuave,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  style: estiloNumero,
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.topRight,
                child: widget.mostrarResultado
                    ? Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.resultado == null
                                ? 'No se puede calcular'
                                : '= ${formatearImporte(widget.resultado!)}',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: tamano * 0.42,
                              color: colores.textoSuave,
                              fontWeight: FontWeight.w500,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        );
      },
    );
  }
}
