import 'package:flutter/material.dart';

import '../core/utils/dinero.dart';

/// Muestra un importe y, cuando cambia, "cuenta" del valor anterior al
/// nuevo en lugar de saltar de golpe.
class ImporteAnimado extends StatelessWidget {
  const ImporteAnimado(
    this.centimos, {
    super.key,
    this.estilo,
    this.conSigno = false,
  });

  final int centimos;
  final TextStyle? estilo;
  final bool conSigno;

  @override
  Widget build(BuildContext context) {
    // TweenAnimationBuilder anima desde el último valor hasta `end` cada vez
    // que `end` cambia. La primera vez no anima.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: centimos.toDouble()),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (context, valor, _) => Text(
        formatearImporte(valor.round(), conSigno: conSigno),
        maxLines: 1,
        // Cifras de ancho fijo: los números no "bailan" al animarse.
        style: (estilo ?? const TextStyle()).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
