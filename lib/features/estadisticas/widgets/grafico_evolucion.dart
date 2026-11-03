import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../core/utils/fechas.dart';
import '../../../data/models/estadisticas.dart';
import '../../../data/models/vista_estadisticas.dart';
import 'comunes.dart';

/// Bloque 2: gastos e ingresos de los últimos 12 meses.
///
/// - Tocar una barra enseña los importes de ese mes.
/// - Tocar el nombre de un mes cambia el periodo a ese mes.
///
/// Doce meses con dos barras no caben bien en un iPhone pequeño, así que
/// cada mes tiene un hueco fijo de 48 pt (cómodo de tocar) y el gráfico se
/// desliza en horizontal. El eje de importes queda fijo a la izquierda.
class GraficoEvolucion extends StatelessWidget {
  const GraficoEvolucion({
    super.key,
    required this.evolucion,
    required this.onElegirMes,
  });

  final EvolucionMensual evolucion;
  final ValueChanged<DateTime> onElegirMes;

  /// Ancho de cada mes.
  static const _hueco = 48.0;

  /// Alto de la zona de barras y de la fila de nombres de mes.
  static const _altoBarras = 190.0;
  static const _altoMeses = 44.0;

  /// Margen arriba para que la etiqueta más alta del eje no se corte.
  static const _margenArriba = 10.0;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final e = evolucion;
    final escala = escalaEje(e.maximo);
    final maxY = escala.maximo.toDouble();
    final media = e.media;
    final limite = e.presupuestoGlobal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloBloque(
          'Evolución mensual',
          detalle:
              'Toca una barra para ver los importes y un mes para ir a él.',
        ),
        Tarjeta(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Leyenda.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    _Leyenda(color: colores.gasto, texto: 'Gastos'),
                    _Leyenda(color: colores.ingreso, texto: 'Ingresos'),
                    if (media != null)
                      _Leyenda(
                        color: colores.textoSuave,
                        texto: 'Media de gastos ${formatearImporte(media)}',
                        discontinua: true,
                      ),
                    if (limite != null)
                      _Leyenda(
                        color: colores.aviso,
                        texto: 'Presupuesto ${formatearImporte(limite)}',
                        linea: true,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: _margenArriba + _altoBarras + _altoMeses,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Eje(escala: escala),
                    Expanded(
                      // reverse: empieza mostrando el final (los meses más
                      // recientes) y se desliza hacia atrás.
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: SizedBox(
                          width: _hueco * e.serie.length,
                          child: Padding(
                            padding: const EdgeInsets.only(top: _margenArriba),
                            child: _barras(context, maxY, escala.intervalo),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _barras(BuildContext context, double maxY, int intervalo) {
    final colores = context.colores;
    final tema = Theme.of(context).colorScheme;
    final e = evolucion;

    return BarChart(
      BarChartData(
        maxY: maxY,
        minY: 0,
        alignment: BarChartAlignment.spaceAround,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: intervalo.toDouble(),
          getDrawingHorizontalLine: (_) =>
              FlLine(color: colores.borde, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: _altoMeses,
              getTitlesWidget: (valor, meta) =>
                  _nombreMes(context, e.serie[valor.toInt()].mes, meta),
            ),
          ),
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            if (e.media != null)
              HorizontalLine(
                y: e.media!.toDouble(),
                color: colores.textoSuave,
                strokeWidth: 1.5,
                dashArray: [6, 4],
              ),
            if (e.presupuestoGlobal != null)
              HorizontalLine(
                y: e.presupuestoGlobal!.toDouble(),
                color: colores.aviso,
                strokeWidth: 1.5,
              ),
          ],
        ),
        barTouchData: BarTouchData(
          // Toda la columna del mes (no solo la barra) responde al toque.
          allowTouchBarBackDraw: true,
          touchExtraThreshold: const EdgeInsets.symmetric(horizontal: 8),
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => tema.inverseSurface,
            tooltipBorderRadius: BorderRadius.circular(10),
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItem: (grupo, indice, rod, rodIndice) {
              final mes = e.serie[indice];
              final estilo = TextStyle(
                color: tema.onInverseSurface,
                fontSize: 12,
                height: 1.4,
              );
              return BarTooltipItem(
                '${capitalizar(DateFormat('MMMM y', 'es_ES').format(mes.mes))}\n',
                estilo.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.left,
                children: [
                  TextSpan(
                    text:
                        'Gastos ${formatearImporte(mes.totales.gastos)}\n'
                        'Ingresos ${formatearImporte(mes.totales.ingresos)}',
                    style: estilo,
                  ),
                ],
              );
            },
          ),
        ),
        barGroups: [
          for (final (i, mes) in e.serie.indexed)
            BarChartGroupData(
              x: i,
              barsSpace: 3,
              barRods: [
                _barra(mes.totales.gastos, colores.gasto, maxY),
                _barra(mes.totales.ingresos, colores.ingreso, maxY),
              ],
            ),
        ],
      ),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  static BarChartRodData _barra(int centimos, Color color, double maxY) =>
      BarChartRodData(
        toY: centimos.toDouble(),
        color: color,
        width: 11,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        // Fondo invisible hasta arriba: tocar encima de la barra también
        // cuenta (con allowTouchBarBackDraw).
        backDrawRodData: BackgroundBarChartRodData(
          show: true,
          toY: maxY,
          color: Colors.transparent,
        ),
      );

  /// "nov" y, en enero y en el primer mes, el año debajo. Se puede tocar
  /// (48 × 44 pt) para ir a ese mes.
  Widget _nombreMes(BuildContext context, DateTime mes, TitleMeta meta) {
    final colores = context.colores;
    final seleccionado =
        evolucion.mesSeleccionado != null &&
        evolucion.mesSeleccionado!.year == mes.year &&
        evolucion.mesSeleccionado!.month == mes.month;
    final conAnio = mes.month == 1 || mes == evolucion.serie.first.mes;
    final primario = Theme.of(context).colorScheme.primary;

    return SideTitleWidget(
      meta: meta,
      space: 0,
      child: Semantics(
        container: true,
        button: true,
        selected: seleccionado,
        label: 'Ver ${DateFormat('MMMM y', 'es_ES').format(mes)}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            onElegirMes(mes);
          },
          child: SizedBox(
            width: _hueco,
            height: _altoMeses,
            // FittedBox: con letra grande, el mes se encoge en vez de
            // salirse de su hueco.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('MMM', 'es_ES').format(mes),
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: seleccionado
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: seleccionado ? primario : colores.textoSuave,
                    ),
                  ),
                  if (conAnio)
                    Text(
                      '${mes.year}',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.25,
                        color: colores.textoSuave,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Las etiquetas del eje de importes, fijas a la izquierda, a la altura
/// de las líneas de la rejilla del gráfico.
class _Eje extends StatelessWidget {
  const _Eje({required this.escala});

  final ({int maximo, int intervalo}) escala;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final pasos = escala.maximo ~/ escala.intervalo;
    const alto = GraficoEvolucion._altoBarras;
    return SizedBox(
      width: 52,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i <= pasos; i++)
            Positioned(
              right: 6,
              // El texto (unos 14 pt de alto) se centra en su línea.
              top: GraficoEvolucion._margenArriba + alto * (1 - i / pasos) - 7,
              child: Text(
                formatearEje(i * escala.intervalo),
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.4,
                  color: colores.textoSuave,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Leyenda extends StatelessWidget {
  const _Leyenda({
    required this.color,
    required this.texto,
    this.discontinua = false,
    this.linea = false,
  });

  final Color color;
  final String texto;
  final bool discontinua;
  final bool linea;

  @override
  Widget build(BuildContext context) {
    final Widget muestra;
    if (discontinua) {
      muestra = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 4,
              height: 2,
              margin: const EdgeInsets.only(right: 2),
              color: color,
            ),
        ],
      );
    } else if (linea) {
      muestra = Container(width: 14, height: 2, color: color);
    } else {
      muestra = Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        muestra,
        const SizedBox(width: 6),
        // Flexible: si no cabe en la línea, el texto se parte.
        Flexible(
          child: Text(
            texto,
            style: TextStyle(fontSize: 12, color: context.colores.textoSuave),
          ),
        ),
      ],
    );
  }
}
