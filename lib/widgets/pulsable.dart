import 'package:flutter/material.dart';

/// Hace que su hijo se encoja un poco mientras se pulsa, como los botones de
/// iOS. Da sensación de respuesta inmediata sin el efecto "onda" de Android.
class Pulsable extends StatefulWidget {
  const Pulsable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.escala = 0.94,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Tamaño mientras se pulsa (0.94 = 94 %).
  final double escala;

  @override
  State<Pulsable> createState() => _PulsableState();
}

class _PulsableState extends State<Pulsable> {
  bool _pulsado = false;

  void _cambiar(bool pulsado) {
    if (_pulsado != pulsado) setState(() => _pulsado = pulsado);
  }

  @override
  Widget build(BuildContext context) {
    final activo = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: activo ? (_) => _cambiar(true) : null,
      onTapUp: activo ? (_) => _cambiar(false) : null,
      onTapCancel: activo ? () => _cambiar(false) : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pulsado ? widget.escala : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
