import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../core/utils/fechas.dart';
import '../../../data/models/vista_estadisticas.dart';
import 'comunes.dart';

/// Bloque 3: cuánto gastas al día, frente al periodo anterior, y (en el
/// mes actual) a cuánto llegarás a fin de mes a este ritmo.
class BloqueMediaDiaria extends StatelessWidget {
  const BloqueMediaDiaria({super.key, required this.datos});

  final MediaDiariaEstadisticas datos;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final d = datos;
    final media = d.media;
    final proyeccion = d.proyeccion;
    final exceso = proyeccion?.exceso;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloBloque(
          'Media diaria de gastos',
          detalle: d.dias == 1
              ? 'Lo gastado en 1 día'
              : 'Lo gastado entre ${d.dias} días',
        ),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                  TextSpan(
                    text: media == null ? '—' : formatearImporte(media),
                    children: [
                      TextSpan(
                        text: ' al día',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: colores.textoSuave,
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: colores.gasto,
                  ),
                ),
              ),
              if (d.mediaAnterior != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Periodo anterior: ${formatearImporte(d.mediaAnterior!)} al día',
                  style: TextStyle(fontSize: 13, color: colores.textoSuave),
                ),
                if (d.diferencia case final dif?) ...[
                  const SizedBox(height: 2),
                  TextoDiferencia(diferencia: dif, subirEsBueno: false),
                ],
              ],
              if (d.gastoPorDia != null && d.diasDelPeriodo.isNotEmpty) ...[
                const SizedBox(height: 14),
                _GraficoDias(datos: d),
              ],
              if (proyeccion != null) ...[
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      size: 20,
                      color: colores.textoSuave,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A este ritmo, terminarás el mes en '
                            '${formatearImporte(proyeccion.total)}.',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (exceso != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              exceso > 0
                                  ? 'Te pasarías ${formatearImporte(exceso)} '
                                        'del presupuesto global '
                                        '(${formatearImporte(proyeccion.limite!)}).'
                                  : 'Te sobrarían ${formatearImporte(-exceso)} '
                                        'del presupuesto global '
                                        '(${formatearImporte(proyeccion.limite!)}).',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: exceso > 0
                                    ? colores.gasto
                                    : colores.ingreso,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Barras pequeñas con el gasto de cada día de la semana o del mes, y la
/// media como línea discontinua. Los días que aún no han llegado salen
/// vacíos.
class _GraficoDias extends StatelessWidget {
  const _GraficoDias({required this.datos});

  final MediaDiariaEstadisticas datos;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final tema = Theme.of(context).colorScheme;
    final dias = datos.diasDelPeriodo;
    final gasto = datos.gastoPorDia!;
    final esSemana = dias.length <= 7;
    final maximo = [
      ...gasto.values,
      datos.media ?? 0,
    ].fold(0, (a, b) => a > b ? a : b);
    // Un poco de aire por encima de la barra más alta.
    final maxY = maximo == 0 ? 1.0 : maximo * 1.15;

    return SizedBox(
      height: 120,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          minY: 0,
          alignment: BarChartAlignment.spaceBetween,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 20,
                getTitlesWidget: (valor, meta) {
                  final dia = dias[valor.toInt()];
                  // En un mes, solo algunos números para que no se monten.
                  final mostrar = esSemana || dia.day == 1 || dia.day % 5 == 0;
                  return SideTitleWidget(
                    meta: meta,
                    space: 4,
                    child: Text(
                      !mostrar
                          ? ''
                          : esSemana
                          ? DateFormat(
                              'EEEEE',
                              'es_ES',
                            ).format(dia).toUpperCase()
                          : '${dia.day}',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: mismoDia(dia, datos.hoy)
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: colores.textoSuave,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (datos.media != null && datos.media! > 0)
                HorizontalLine(
                  y: datos.media!.toDouble(),
                  color: colores.textoSuave,
                  strokeWidth: 1,
                  dashArray: [4, 3],
                ),
            ],
          ),
          barTouchData: BarTouchData(
            allowTouchBarBackDraw: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => tema.inverseSurface,
              tooltipBorderRadius: BorderRadius.circular(8),
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItem: (grupo, indice, rod, rodIndice) => BarTooltipItem(
                '${etiquetaDiaCorta(dias[indice])}\n',
                TextStyle(
                  color: tema.onInverseSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                children: [
                  TextSpan(
                    text: formatearImporte(gasto[dias[indice]] ?? 0),
                    style: TextStyle(
                      color: tema.onInverseSurface,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          barGroups: [
            for (final (i, dia) in dias.indexed)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: (gasto[dia] ?? 0).toDouble(),
                    color: dia.isAfter(datos.hoy)
                        ? colores.pista
                        : colores.gasto.withValues(
                            alpha: mismoDia(dia, datos.hoy) ? 1 : 0.75,
                          ),
                    width: esSemana ? 18 : 5,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(2),
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: Colors.transparent,
                    ),
                  ),
                ],
              ),
          ],
        ),
        duration: const Duration(milliseconds: 500),
      ),
    );
  }
}
