import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../widgets/importe_animado.dart';

/// Un trozo del anillo: lo gastado en una categoría (o, con una cuenta
/// filtrada, lo que ha salido de ella por transferencias).
class SeccionAnillo {
  const SeccionAnillo({required this.color, required this.centimos});

  final Color color;
  final int centimos;
}

/// Gráfico de anillo con el reparto de gastos y, dentro, los ingresos y
/// gastos del periodo.
class AnilloGastos extends StatelessWidget {
  const AnilloGastos({
    super.key,
    required this.radio,
    required this.grosor,
    required this.secciones,
    required this.ingresos,
    required this.gastos,
    this.transferencias = 0,
    required this.onTap,
  });

  final double radio;
  final double grosor;

  /// Una sección por categoría, en el mismo orden que los iconos. Las que
  /// valen 0 no se pintan, pero se pasan igualmente: así, al cambiar de
  /// periodo, fl_chart anima cada sección desde su valor anterior.
  final List<SeccionAnillo> secciones;
  final int ingresos;
  final int gastos;

  /// La parte de [gastos] que son transferencias (con filtro de cuenta).
  final int transferencias;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final conValor = secciones.where((s) => s.centimos > 0).length;
    // El texto central cabe en el cuadrado inscrito en el hueco del anillo.
    final ladoCentro = (radio - grosor) * 2 * 0.72;

    return Semantics(
      button: true,
      label:
          'Ingresos ${formatearImporte(ingresos)}, '
          'gastos ${formatearImporte(gastos)}'
          '${transferencias > 0 ? ', de ellos ${formatearImporte(transferencias)} en transferencias' : ''}'
          '. Ver movimientos',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Pista de fondo: se ve cuando aún no hay gastos.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: colores.pista, width: grosor),
                ),
              ),
            ),
            Positioned.fill(
              child: PieChart(
                PieChartData(
                  startDegreeOffset: -90, // empieza arriba, como los iconos
                  centerSpaceRadius: radio - grosor,
                  sectionsSpace: conValor > 1 ? 2.5 : 0,
                  pieTouchData: PieTouchData(enabled: false),
                  sections: [
                    for (final s in secciones)
                      PieChartSectionData(
                        value: s.centimos.toDouble(),
                        color: s.color,
                        radius: grosor,
                        showTitle: false,
                      ),
                  ],
                ),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
              ),
            ),
            SizedBox.square(
              dimension: ladoCentro,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: ladoCentro,
                  child: _TotalesCentro(
                    ingresos: ingresos,
                    gastos: gastos,
                    ancho: ladoCentro,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalesCentro extends StatelessWidget {
  const _TotalesCentro({
    required this.ingresos,
    required this.gastos,
    required this.ancho,
  });

  final int ingresos;
  final int gastos;
  final double ancho;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final etiqueta = TextStyle(
      fontSize: (ancho * 0.085).clamp(11.0, 14.0),
      fontWeight: FontWeight.w500,
      color: colores.textoSuave,
    );

    // FittedBox en cada importe: si es muy largo, se reduce en vez de
    // salirse del anillo.
    Widget importe(int centimos, double factor, Color color) => FittedBox(
      fit: BoxFit.scaleDown,
      child: ImporteAnimado(
        centimos,
        estilo: TextStyle(
          fontSize: ancho * factor,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Ingresos', style: etiqueta),
        importe(ingresos, 0.13, colores.ingreso),
        SizedBox(height: ancho * 0.07),
        Text('Gastos', style: etiqueta),
        importe(gastos, 0.165, colores.gasto),
      ],
    );
  }
}
