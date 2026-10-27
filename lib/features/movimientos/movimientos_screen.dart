import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/colores_tino.dart';
import '../../core/utils/dinero.dart';
import '../../core/utils/fechas.dart';
import '../../data/database/app_database.dart';
import '../../data/models/resumen_periodo.dart';
import '../../providers/periodo_providers.dart';
import '../../widgets/icono_circular.dart';
import '../../widgets/importe_animado.dart';
import 'widgets/fila_movimiento.dart';

enum _Agrupacion { categoria, fecha }

/// Movimientos del periodo, agrupados por categoría (desplegables) o por
/// fecha.
class MovimientosScreen extends ConsumerStatefulWidget {
  const MovimientosScreen({super.key});

  @override
  ConsumerState<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends ConsumerState<MovimientosScreen> {
  _Agrupacion _agrupacion = _Agrupacion.categoria;

  /// Grupos de categoría desplegados.
  final Set<String> _abiertos = {};

  void _alternar(String clave) {
    HapticFeedback.selectionClick();
    setState(
      () => _abiertos.contains(clave)
          ? _abiertos.remove(clave)
          : _abiertos.add(clave),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final periodo = ref.watch(periodoProvider);
    final resumen = ref.watch(resumenPeriodoProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Movimientos'),
            Text(
              periodo.titulo(),
              style: TextStyle(fontSize: 12, color: colores.textoSuave),
            ),
          ],
        ),
      ),
      body: resumen == null
          ? const Center(child: CircularProgressIndicator.adaptive())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _TarjetaTotales(resumen: resumen),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: CupertinoSlidingSegmentedControl<_Agrupacion>(
                      groupValue: _agrupacion,
                      onValueChanged: (valor) {
                        if (valor != null) setState(() => _agrupacion = valor);
                      },
                      children: const {
                        _Agrupacion.categoria: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text('Por categoría'),
                        ),
                        _Agrupacion.fecha: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text('Por fecha'),
                        ),
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: resumen.estaVacio
                      ? const _SinMovimientos()
                      : AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _agrupacion == _Agrupacion.categoria
                              ? _ListaPorCategoria(
                                  key: const ValueKey('categoria'),
                                  resumen: resumen,
                                  abiertos: _abiertos,
                                  onAlternar: _alternar,
                                )
                              : _ListaPorFecha(
                                  key: const ValueKey('fecha'),
                                  resumen: resumen,
                                ),
                        ),
                ),
              ],
            ),
    );
  }
}

/// Ingresos, gastos y saldo del periodo.
class _TarjetaTotales extends StatelessWidget {
  const _TarjetaTotales({required this.resumen});

  final ResumenPeriodo resumen;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;

    Widget dato(
      String etiqueta,
      int centimos,
      Color color, {
      bool conSigno = false,
    }) {
      return Expanded(
        child: Column(
          children: [
            Text(
              etiqueta,
              style: TextStyle(fontSize: 12, color: colores.textoSuave),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: ImporteAnimado(
                centimos,
                conSigno: conSigno,
                estilo: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          dato('Ingresos', resumen.ingresos, colores.ingreso),
          dato('Gastos', resumen.gastos, colores.gasto),
          dato(
            'Saldo',
            resumen.saldo,
            resumen.saldo < 0 ? colores.gasto : colores.ingreso,
            conSigno: true,
          ),
        ],
      ),
    );
  }
}

class _ListaPorCategoria extends StatelessWidget {
  const _ListaPorCategoria({
    super.key,
    required this.resumen,
    required this.abiertos,
    required this.onAlternar,
  });

  final ResumenPeriodo resumen;
  final Set<String> abiertos;
  final ValueChanged<String> onAlternar;

  @override
  Widget build(BuildContext context) {
    final grupos = agruparPorCategoria(resumen.movimientos);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: grupos.length,
      itemBuilder: (context, i) {
        final grupo = grupos[i];
        final clave = '${grupo.tipo.name}-${grupo.categoria?.id}';
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _TarjetaGrupo(
            grupo: grupo,
            gastosTotales: resumen.gastos,
            abierto: abiertos.contains(clave),
            onTap: () => onAlternar(clave),
          ),
        );
      },
    );
  }
}

/// Tarjeta desplegable de una categoría.
class _TarjetaGrupo extends StatelessWidget {
  const _TarjetaGrupo({
    required this.grupo,
    required this.gastosTotales,
    required this.abierto,
    required this.onTap,
  });

  final GrupoCategoria grupo;
  final int gastosTotales;
  final bool abierto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final categoria = grupo.categoria;
    final color = categoria != null
        ? Color(categoria.color)
        : colores.transferencia;
    final esGasto = grupo.tipo == TipoMovimiento.gasto;
    final proporcion = esGasto && gastosTotales > 0
        ? grupo.total / gastosTotales
        : null;
    final n = grupo.movimientos.length;

    final (colorImporte, importe) = switch (grupo.tipo) {
      TipoMovimiento.gasto => (colores.gasto, -grupo.total),
      TipoMovimiento.ingreso => (colores.ingreso, grupo.total),
      TipoMovimiento.transferencia => (colores.transferencia, grupo.total),
    };

    // Material (y no Container) para que el InkWell pinte el resaltado
    // al pulsar encima del color de la tarjeta.
    return Material(
      color: colores.tarjeta,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconoCircular(
                        icono: categoria?.icono ?? 'transferencia',
                        color: color,
                        tamano: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              categoria?.nombre ?? 'Transferencias',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              n == 1 ? '1 movimiento' : '$n movimientos',
                              style: TextStyle(
                                fontSize: 13,
                                color: colores.textoSuave,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatearImporte(
                              importe,
                              conSigno:
                                  grupo.tipo != TipoMovimiento.transferencia,
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: colorImporte,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          if (proporcion != null)
                            Text(
                              '${(proporcion * 100).toStringAsFixed(proporcion < 0.1 ? 1 : 0).replaceAll('.', ',')} %',
                              style: TextStyle(
                                fontSize: 13,
                                color: colores.textoSuave,
                              ),
                            ),
                        ],
                      ),
                      AnimatedRotation(
                        turns: abierto ? 0.5 : 0,
                        duration: const Duration(milliseconds: 220),
                        child: Icon(
                          Icons.expand_more_rounded,
                          color: colores.textoSuave,
                        ),
                      ),
                    ],
                  ),
                  if (proporcion != null) ...[
                    const SizedBox(height: 10),
                    // Barra con el % que supone del gasto total.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: proporcion),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, valor, _) => LinearProgressIndicator(
                          value: valor,
                          minHeight: 5,
                          color: color,
                          backgroundColor: colores.pista,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // AnimatedSize anima el cambio de alto al desplegar / plegar.
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: abierto
                ? Column(
                    children: [
                      for (final m in grupo.movimientos) ...[
                        const Divider(indent: 14, endIndent: 14),
                        FilaMovimiento(detalle: m, mostrarCategoria: false),
                      ],
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _ListaPorFecha extends StatelessWidget {
  const _ListaPorFecha({super.key, required this.resumen});

  final ResumenPeriodo resumen;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final dias = agruparPorDia(resumen.movimientos);

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: dias.length,
      itemBuilder: (context, i) {
        final dia = dias[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 14, 6, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      etiquetaDiaLarga(dia.dia),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colores.textoSuave,
                      ),
                    ),
                  ),
                  Text(
                    formatearImporte(dia.neto, conSigno: true),
                    style: TextStyle(
                      fontSize: 13,
                      color: colores.textoSuave,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colores.tarjeta,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  for (final (j, m) in dia.movimientos.indexed) ...[
                    if (j > 0) const Divider(indent: 64, endIndent: 14),
                    FilaMovimiento(detalle: m),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SinMovimientos extends StatelessWidget {
  const _SinMovimientos();

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 56,
              color: colores.textoSuave.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Sin movimientos en este periodo',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Apunta uno con los botones − y + o tocando una categoría del anillo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colores.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}
