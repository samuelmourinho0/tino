import 'package:flutter/material.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../data/models/estadisticas.dart';
import '../../../data/models/vista_estadisticas.dart';
import '../../../widgets/icono_circular.dart';
import '../../../widgets/importe_animado.dart';
import 'comunes.dart';

/// Bloque 1: gastos, ingresos y balance del periodo con la diferencia
/// frente al anterior, y debajo el desglose por categoría.
class BloqueResumen extends StatelessWidget {
  const BloqueResumen({super.key, required this.resumen});

  final ResumenEstadisticas resumen;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final r = resumen;
    final plan = r.plan;
    final ahora = DateTime.now();
    // "Octubre completo: 1.234,56 €", solo si se compara un trozo.
    String? completo(int Function(Totales t) campo, {bool conSigno = false}) =>
        plan != null && plan.recortado && r.anteriorCompleto != null
        ? '${plan.etiquetaAnteriorCompleto}: '
              '${formatearImporte(campo(r.anteriorCompleto!), conSigno: conSigno)}'
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloBloque(
          'Resumen',
          detalle: plan == null
              ? 'En «Todo» no hay periodo anterior con el que comparar.'
              : 'Comparado con ${plan.describirAnterior(ahora: ahora)}'
                    '${plan.recortado ? ' (los mismos días)' : ''}',
        ),
        // Gastos e ingresos lado a lado; IntrinsicHeight iguala su alto.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _TarjetaTotal(
                  etiqueta: 'Gastos',
                  centimos: r.totales.gastos,
                  color: colores.gasto,
                  diferencia: r.difGastos,
                  subirEsBueno: false,
                  completo: completo((t) => t.gastos),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TarjetaTotal(
                  etiqueta: 'Ingresos',
                  centimos: r.totales.ingresos,
                  color: colores.ingreso,
                  diferencia: r.difIngresos,
                  subirEsBueno: true,
                  completo: completo((t) => t.ingresos),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _TarjetaTotal(
          etiqueta: 'Balance (ingresos − gastos)',
          centimos: r.totales.balance,
          conSigno: true,
          color: r.totales.balance < 0 ? colores.gasto : colores.ingreso,
          diferencia: r.difBalance,
          subirEsBueno: true,
          completo: completo((t) => t.balance, conSigno: true),
        ),
        if (r.categorias.isNotEmpty) ...[
          const TituloBloque('Gastos por categoría'),
          Tarjeta(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                for (final (i, fila) in r.categorias.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  _FilaCategoria(fila: fila),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TarjetaTotal extends StatelessWidget {
  const _TarjetaTotal({
    required this.etiqueta,
    required this.centimos,
    required this.color,
    required this.diferencia,
    required this.subirEsBueno,
    required this.completo,
    this.conSigno = false,
  });

  final String etiqueta;
  final int centimos;
  final Color color;
  final Diferencia? diferencia;
  final bool subirEsBueno;
  final String? completo;
  final bool conSigno;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: colores.textoSuave),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: ImporteAnimado(
              centimos,
              conSigno: conSigno,
              estilo: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          if (diferencia != null) ...[
            const SizedBox(height: 4),
            TextoDiferencia(
              diferencia: diferencia!,
              subirEsBueno: subirEsBueno,
            ),
          ],
          if (completo != null) ...[
            const SizedBox(height: 4),
            Text(
              completo!,
              style: TextStyle(fontSize: 12, color: colores.textoSuave),
            ),
          ],
        ],
      ),
    );
  }
}

/// Categoría con su parte del total (barra y %), el importe y la
/// diferencia con el periodo anterior. La de las transferencias (con una
/// cuenta filtrada) va en gris, como su tramo del anillo.
///
/// No hace nada al tocarla: la lista de movimientos aún no se puede
/// filtrar por categoría (apuntado para más adelante).
class _FilaCategoria extends StatelessWidget {
  const _FilaCategoria({required this.fila});

  final FilaCategoria fila;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final c = fila.categoria;
    final nombre = c?.nombre ?? 'Transferencias';
    final archivada = c?.archivada ?? false;
    final color = c == null ? colores.neutro : Color(c.color);
    final porcentaje = fila.porcentaje;

    return Semantics(
      container: true,
      label: [
        '$nombre${archivada ? ' (archivada)' : ''}: '
            '${formatearImporte(fila.centimos)}, '
            '${porcentaje.round()} por ciento del gasto',
        if (fila.diferencia case final d? when d.centimos != 0)
          '${d.sube ? 'sube' : 'baja'} ${formatearImporte(d.centimos.abs())}',
      ].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconoCircular(
              icono: c?.icono ?? 'transferencia',
              color: color,
              tamano: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: nombre,
                            children: [
                              if (archivada)
                                TextSpan(
                                  text: ' · archivada',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: colores.textoSuave,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatearImporte(fila.centimos),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // Parte del total: barra fina del color de la
                      // categoría.
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: (porcentaje / 100).clamp(0, 1)),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                            builder: (context, valor, _) =>
                                LinearProgressIndicator(
                                  value: valor,
                                  minHeight: 4,
                                  color: color,
                                  backgroundColor: colores.pista,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${porcentaje.round()}\u00A0%',
                        style: TextStyle(
                          fontSize: 12,
                          color: colores.textoSuave,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (fila.diferencia != null) ...[
                        const SizedBox(width: 8),
                        // Con el % del total al lado, aquí basta en euros.
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 110),
                          child: TextoDiferencia(
                            diferencia: fila.diferencia!,
                            subirEsBueno: false,
                            conPorcentaje: false,
                            tamano: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
