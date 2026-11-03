import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../core/utils/fechas.dart';
import '../../../data/models/estado_presupuestos.dart';
import '../../../widgets/importe_animado.dart';
import '../../../widgets/progreso_presupuesto.dart';

/// El anillo en modo presupuesto: se llena según lo gastado del mes y
/// cambia de color al 80 % (ámbar) y al pasarse (rojo). Dentro, lo que
/// queda.
class AnilloPresupuesto extends StatelessWidget {
  const AnilloPresupuesto({
    super.key,
    required this.radio,
    required this.grosor,
    required this.estado,
    required this.mes,
    required this.onTap,
  });

  final double radio;
  final double grosor;

  /// El global o la suma de los de categoría. Null si no hay ninguno.
  final EstadoPresupuesto? estado;

  /// Día 1 del mes que se ve.
  final DateTime mes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final e = estado;
    final color = e == null ? colores.pista : colorNivel(context, e.nivel);
    final ladoCentro = (radio - grosor) * 2 * 0.72;

    return Semantics(
      button: true,
      label: e == null
          ? 'No tienes presupuestos. Crear uno'
          : '${_Textos.de(e, mes).etiqueta} '
                '${formatearImporte(e.restante.abs())} de '
                '${formatearImporte(e.limite)}. Ver presupuestos',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              // Se llena desde 0 al aparecer y, después, desde donde
              // estuviera; el color también cambia poco a poco.
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                  begin: 0,
                  end: (e?.proporcion ?? 0).clamp(0.0, 1.0),
                ),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, valor, _) => TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color),
                  duration: const Duration(milliseconds: 300),
                  builder: (context, colorActual, _) => CustomPaint(
                    painter: _PintorProgreso(
                      valor: valor,
                      color: colorActual ?? color,
                      pista: colores.pista,
                      grosor: grosor,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox.square(
              dimension: ladoCentro,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: ladoCentro,
                  child: e == null
                      ? _SinPresupuestos(ancho: ladoCentro)
                      : _Centro(estado: e, mes: mes, ancho: ladoCentro),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pinta la pista completa y, encima, el arco de lo gastado desde arriba
/// en el sentido de las agujas del reloj.
class _PintorProgreso extends CustomPainter {
  _PintorProgreso({
    required this.valor,
    required this.color,
    required this.pista,
    required this.grosor,
  });

  final double valor;
  final Color color;
  final Color pista;
  final double grosor;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final radio = size.shortestSide / 2 - grosor / 2;
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;

    canvas.drawCircle(centro, radio, pincel..color = pista);
    if (valor <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio),
      -math.pi / 2,
      2 * math.pi * valor,
      false,
      pincel
        ..color = color
        ..strokeCap = valor >= 1 ? StrokeCap.butt : StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PintorProgreso antes) =>
      antes.valor != valor ||
      antes.color != color ||
      antes.pista != pista ||
      antes.grosor != grosor;
}

/// Frases según el mes: en uno pasado, lo que sobró; en el actual o uno
/// futuro, lo que queda.
class _Textos {
  const _Textos(this.etiqueta, this.diasRestantes);

  factory _Textos.de(EstadoPresupuesto e, DateTime mes) {
    final hoy = DateTime.now();
    final pasado = mes.isBefore(DateTime(hoy.year, hoy.month));
    final actual = mes.year == hoy.year && mes.month == hoy.month;
    final sobra = e.restante >= 0;
    return _Textos(switch ((pasado, sobra)) {
      (true, true) => 'Te sobraron',
      (true, false) => 'Te pasaste',
      (false, true) => 'Te quedan',
      (false, false) => 'Te has pasado',
    }, actual ? diasDelMes(hoy.year, hoy.month) - hoy.day + 1 : null);
  }

  final String etiqueta;

  /// Días que faltan contando hoy; solo en el mes actual.
  final int? diasRestantes;
}

class _Centro extends StatelessWidget {
  const _Centro({required this.estado, required this.mes, required this.ancho});

  final EstadoPresupuesto estado;
  final DateTime mes;
  final double ancho;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final textos = _Textos.de(estado, mes);
    final pequeno = TextStyle(
      fontSize: (ancho * 0.085).clamp(11.0, 14.0),
      fontWeight: FontWeight.w500,
      color: colores.textoSuave,
    );
    final dias = textos.diasRestantes;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(textos.etiqueta, style: pequeno),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ImporteAnimado(
            estado.restante.abs(),
            estilo: TextStyle(
              fontSize: ancho * 0.17,
              fontWeight: FontWeight.w700,
              color: colorNivel(context, estado.nivel),
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          // Sin global, el total es la suma de los de categoría: los gastos
          // de categorías sin presupuesto (el alquiler…) no cuentan.
          child: Text(
            estado.esSuma
                ? 'de ${formatearImporte(estado.limite)} en categorías'
                : 'de ${formatearImporte(estado.limite)}',
            style: pequeno,
          ),
        ),
        if (dias != null && estado.restante > 0) ...[
          SizedBox(height: ancho * 0.05),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${formatearImporte(estado.restante ~/ dias)} al día',
              style: pequeno.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ],
    );
  }
}

class _SinPresupuestos extends StatelessWidget {
  const _SinPresupuestos({required this.ancho});

  final double ancho;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.donut_large_rounded,
          size: ancho * 0.22,
          color: colores.textoSuave,
        ),
        SizedBox(height: ancho * 0.04),
        Text(
          'Sin presupuestos',
          style: TextStyle(
            fontSize: (ancho * 0.1).clamp(12.0, 16.0),
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          'Toca para crear uno',
          style: TextStyle(
            fontSize: (ancho * 0.085).clamp(11.0, 14.0),
            color: colores.textoSuave,
          ),
        ),
      ],
    );
  }
}
