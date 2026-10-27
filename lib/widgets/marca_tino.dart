import 'package:flutter/material.dart';

import '../core/theme/colores_tino.dart';

/// Logotipo de texto de TINO: la "O" final es un anillo, como el gráfico de
/// la pantalla principal (y como una diana: tener tino es acertar).
class MarcaTino extends StatelessWidget {
  const MarcaTino({super.key, this.tamano = 20});

  /// Tamaño de letra.
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final estilo = TextStyle(
      fontSize: tamano,
      fontWeight: FontWeight.w800,
      letterSpacing: tamano * 0.18,
      color: color,
      height: 1,
    );
    final anillo = tamano * 0.78;
    return Semantics(
      label: 'TINO',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('TIN', style: estilo),
          Container(
            width: anillo,
            height: anillo,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ColoresTino.marca, width: tamano * 0.2),
            ),
          ),
        ],
      ),
    );
  }
}
