import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/periodo_providers.dart';

/// Permite cambiar de periodo deslizando el dedo a izquierda o derecha.
///
/// Mientras arrastras, el contenido te sigue (a medio ritmo, como si
/// ofreciera resistencia). Al soltar con suficiente recorrido o velocidad,
/// sale por un lado, cambia el periodo y el nuevo entra por el otro.
class DeslizadorPeriodo extends ConsumerStatefulWidget {
  const DeslizadorPeriodo({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DeslizadorPeriodo> createState() => _DeslizadorPeriodoState();
}

class _DeslizadorPeriodoState extends ConsumerState<DeslizadorPeriodo>
    with SingleTickerProviderStateMixin {
  /// Desplazamiento horizontal actual del contenido, en puntos.
  double _desplazamiento = 0;

  /// "unbounded" porque anima un desplazamiento en puntos (puede ser
  /// negativo o mayor que 1), no un valor entre 0 y 1.
  late final AnimationController _animacion = AnimationController.unbounded(
    vsync: this,
  )..addListener(() => setState(() => _desplazamiento = _animacion.value));

  static const _maximo = 90.0;
  static const _recorridoParaCambiar = 30.0;
  static const _velocidadParaCambiar = 600.0;

  @override
  void dispose() {
    _animacion.dispose();
    super.dispose();
  }

  void _alArrastrar(DragUpdateDetails detalles) {
    _animacion.stop();
    setState(() {
      _desplazamiento = (_desplazamiento + detalles.delta.dx * 0.5).clamp(
        -_maximo,
        _maximo,
      );
    });
  }

  void _alSoltar(DragEndDetails detalles) {
    final velocidad = detalles.primaryVelocity ?? 0;
    final rapido = velocidad.abs() > _velocidadParaCambiar;
    final cambia =
        ref.read(periodoProvider).esNavegable &&
        (rapido || _desplazamiento.abs() > _recorridoParaCambiar);

    if (!cambia) {
      _volverAlCentro();
      return;
    }
    // Dedo hacia la derecha → periodo anterior (como pasar páginas hacia
    // atrás); hacia la izquierda → siguiente.
    final haciaDerecha = (rapido ? velocidad : _desplazamiento) > 0;
    _cambiar(haciaDerecha ? -1 : 1);
  }

  void _volverAlCentro() {
    _animacion.value = _desplazamiento;
    _animacion.animateTo(
      0,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  /// [direccion]: −1 = anterior, 1 = siguiente.
  Future<void> _cambiar(int direccion) async {
    HapticFeedback.selectionClick();
    // 1. Sale hacia el lado del dedo.
    _animacion.value = _desplazamiento;
    await _animacion.animateTo(
      -direccion * _maximo,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeIn,
    );
    if (!mounted) return;
    // 2. Cambia el periodo y el nuevo entra por el otro lado.
    final periodo = ref.read(periodoProvider.notifier);
    direccion > 0 ? periodo.siguiente() : periodo.anterior();
    _animacion.value = direccion * _maximo;
    await _animacion.animateTo(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final opacidad = 1 - (_desplazamiento.abs() / _maximo * 0.6);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: _alArrastrar,
      onHorizontalDragEnd: _alSoltar,
      onHorizontalDragCancel: _volverAlCentro,
      child: Opacity(
        opacity: opacidad.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(_desplazamiento, 0),
          child: widget.child,
        ),
      ),
    );
  }
}
