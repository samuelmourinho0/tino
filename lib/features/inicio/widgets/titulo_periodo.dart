import 'package:flutter/material.dart';

import '../../../data/models/periodo.dart';

/// Título del periodo que, al cambiar, se desliza en la dirección del
/// cambio: el mes siguiente entra por la derecha y el anterior por la
/// izquierda. Si cambia el tipo (de mes a semana), simplemente se funde.
class TituloPeriodo extends StatefulWidget {
  const TituloPeriodo({super.key, required this.periodo, this.estilo});

  final Periodo periodo;
  final TextStyle? estilo;

  @override
  State<TituloPeriodo> createState() => _TituloPeriodoState();
}

class _TituloPeriodoState extends State<TituloPeriodo> {
  /// 1 = hacia el futuro, −1 = hacia el pasado, 0 = cambio de tipo.
  int _direccion = 0;

  @override
  void didUpdateWidget(TituloPeriodo anterior) {
    super.didUpdateWidget(anterior);
    final a = anterior.periodo;
    final b = widget.periodo;
    if (a == b) return;
    _direccion = a.tipo == b.tipo && a.inicio != null && b.inicio != null
        ? (b.inicio!.isAfter(a.inicio!) ? 1 : -1)
        : 0;
  }

  @override
  Widget build(BuildContext context) {
    final clave = ValueKey(widget.periodo);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animacion) {
        // El que entra viene de un lado y el que sale se va por el otro.
        final entra = child.key == clave;
        final desde = Offset(0.35 * _direccion * (entra ? 1 : -1), 0);
        return FadeTransition(
          opacity: animacion,
          child: SlideTransition(
            position: Tween(begin: desde, end: Offset.zero).animate(animacion),
            child: child,
          ),
        );
      },
      child: Text(
        widget.periodo.titulo(),
        key: clave,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: widget.estilo,
      ),
    );
  }
}
