import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/colores_tino.dart';
import '../../core/utils/dinero.dart';
import '../../core/utils/fechas.dart';
import '../../data/database/app_database.dart';
import '../../data/models/busqueda.dart';
import '../../data/models/movimiento_detalle.dart';
import '../../data/models/resumen_periodo.dart';
import '../../providers/datos_providers.dart';
import '../../providers/periodo_providers.dart';
import '../../widgets/icono_circular.dart';
import '../../widgets/importe_animado.dart';
import 'widgets/acciones_movimiento.dart';
import 'widgets/fila_movimiento.dart';

enum _Agrupacion { categoria, fecha }

/// Movimientos del periodo, agrupados por categoría (desplegables) o por
/// fecha, con buscador.
///
/// - Tocar un movimiento: editar, duplicar o borrar.
/// - Deslizarlo hacia la izquierda: borrar (con "Deshacer").
class MovimientosScreen extends ConsumerStatefulWidget {
  const MovimientosScreen({super.key});

  @override
  ConsumerState<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends ConsumerState<MovimientosScreen> {
  _Agrupacion _agrupacion = _Agrupacion.categoria;

  /// Grupos de categoría desplegados.
  final Set<String> _abiertos = {};

  bool _buscando = false;
  String _consulta = '';
  final _busqueda = TextEditingController();

  /// Movimientos borrados deslizando. Se ocultan al instante, sin esperar a
  /// que la base de datos avise del cambio: Dismissible exige que la fila
  /// desaparezca en ese mismo momento.
  final Set<int> _ocultos = {};

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _alternar(String clave) {
    HapticFeedback.selectionClick();
    setState(
      () => _abiertos.contains(clave)
          ? _abiertos.remove(clave)
          : _abiertos.add(clave),
    );
  }

  void _cerrarBusqueda() {
    _busqueda.clear();
    setState(() {
      _buscando = false;
      _consulta = '';
    });
  }

  void _abrir(MovimientoDetalle detalle) {
    HapticFeedback.selectionClick();
    mostrarAccionesMovimiento(context, ref, detalle);
  }

  void _borrar(Movimiento movimiento) {
    setState(() => _ocultos.add(movimiento.id));
    borrarConDeshacer(
      messenger: ScaffoldMessenger.of(context),
      repositorio: ref.read(movimientosRepositoryProvider),
      movimiento: movimiento,
      alDeshacer: () {
        if (mounted) setState(() => _ocultos.remove(movimiento.id));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final periodo = ref.watch(periodoProvider);
    final todos = ref.watch(resumenPeriodoProvider)?.movimientos;
    final cuentaId = ref.watch(cuentaFiltroProvider);

    // Lo que se ve: sin los borrados y filtrado por la búsqueda. Los
    // totales de arriba se recalculan con ello, así que al buscar
    // "mercadona" ves cuánto has gastado allí este periodo.
    final resumen = todos == null
        ? null
        : ResumenPeriodo.calcular(
            filtrarMovimientos([
              for (final m in todos)
                if (!_ocultos.contains(m.movimiento.id)) m,
            ], _consulta),
            cuentaId: cuentaId,
          );

    final Widget contenido;
    if (resumen == null) {
      contenido = const Center(child: CircularProgressIndicator.adaptive());
    } else if (resumen.estaVacio) {
      contenido = _consulta.trim().isEmpty
          ? const _Vacio(
              icono: Icons.receipt_long_rounded,
              titulo: 'Sin movimientos en este periodo',
              texto: 'Apunta uno con los botones − y + o tocando una categoría del anillo.',
            )
          : _Vacio(
              icono: Icons.search_off_rounded,
              titulo: 'Nada coincide con «${_consulta.trim()}»',
              texto: 'Busca por nota, categoría, cuenta o importe (12,50).',
            );
    } else if (_agrupacion == _Agrupacion.categoria) {
      contenido = _ListaPorCategoria(
        key: const ValueKey('categoria'),
        resumen: resumen,
        // Al buscar se despliega todo para ver los resultados.
        estaAbierto: (clave) =>
            _consulta.trim().isNotEmpty || _abiertos.contains(clave),
        onAlternar: _alternar,
        onTocar: _abrir,
        onBorrar: _borrar,
      );
    } else {
      contenido = _ListaPorFecha(
        key: const ValueKey('fecha'),
        resumen: resumen,
        onTocar: _abrir,
        onBorrar: _borrar,
      );
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: _buscando ? 0 : null,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _buscando
              ? CupertinoSearchTextField(
                  key: const ValueKey('buscador'),
                  controller: _busqueda,
                  autofocus: true,
                  placeholder: 'Nota, categoría, importe…',
                  onChanged: (texto) => setState(() => _consulta = texto),
                )
              : Column(
                  key: const ValueKey('titulo'),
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
        actions: [
          if (_buscando)
            TextButton(
              onPressed: _cerrarBusqueda,
              child: const Text('Cancelar'),
            )
          else
            IconButton(
              tooltip: 'Buscar',
              icon: const Icon(Icons.search_rounded),
              onPressed: () => setState(() => _buscando = true),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          if (resumen != null)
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: contenido,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ingresos, gastos y saldo del periodo (o de los resultados de búsqueda).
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

/// Fila que se puede tocar (acciones) y deslizar a la izquierda (borrar).
class _FilaInteractiva extends ConsumerWidget {
  const _FilaInteractiva({
    required this.detalle,
    required this.onTocar,
    required this.onBorrar,
    this.mostrarCategoria = true,
  });

  final MovimientoDetalle detalle;
  final ValueChanged<MovimientoDetalle> onTocar;
  final ValueChanged<Movimiento> onBorrar;
  final bool mostrarCategoria;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(detalle.movimiento.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: context.colores.gasto,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => onBorrar(detalle.movimiento),
      child: InkWell(
        onTap: () => onTocar(detalle),
        child: FilaMovimiento(
          detalle: detalle,
          mostrarCategoria: mostrarCategoria,
          cuentaReferenciaId: ref.watch(cuentaFiltroProvider),
        ),
      ),
    );
  }
}

class _ListaPorCategoria extends StatelessWidget {
  const _ListaPorCategoria({
    super.key,
    required this.resumen,
    required this.estaAbierto,
    required this.onAlternar,
    required this.onTocar,
    required this.onBorrar,
  });

  final ResumenPeriodo resumen;
  final bool Function(String clave) estaAbierto;
  final ValueChanged<String> onAlternar;
  final ValueChanged<MovimientoDetalle> onTocar;
  final ValueChanged<Movimiento> onBorrar;

  @override
  Widget build(BuildContext context) {
    final grupos = agruparPorCategoria(
      resumen.movimientos,
      cuentaId: resumen.cuentaId,
    );
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      // Al hacer scroll se cierra el teclado del buscador.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: grupos.length,
      itemBuilder: (context, i) {
        final grupo = grupos[i];
        final clave = '${grupo.tipo.name}-${grupo.categoria?.id}';
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _TarjetaGrupo(
            grupo: grupo,
            gastosTotales: resumen.gastos,
            conCuenta: resumen.cuentaId != null,
            abierto: estaAbierto(clave),
            onTap: () => onAlternar(clave),
            onTocar: onTocar,
            onBorrar: onBorrar,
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
    required this.conCuenta,
    required this.abierto,
    required this.onTap,
    required this.onTocar,
    required this.onBorrar,
  });

  final GrupoCategoria grupo;

  /// Lo que salió en el periodo (con filtro de cuenta, también por
  /// transferencias): la barra de cada categoría es su parte de esto.
  final int gastosTotales;

  /// Se filtra por una cuenta: las transferencias llevan signo.
  final bool conCuenta;
  final bool abierto;
  final VoidCallback onTap;
  final ValueChanged<MovimientoDetalle> onTocar;
  final ValueChanged<Movimiento> onBorrar;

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

    // Gastos e ingresos con su signo. Las transferencias, sin filtro, sin
    // signo (no cambian tu dinero); con una cuenta, lo que le entra menos
    // lo que sale de ella.
    final conSigno = grupo.tipo != TipoMovimiento.transferencia || conCuenta;
    final importe = conSigno ? grupo.neto : grupo.total;
    final colorImporte = !conSigno
        ? colores.transferencia
        : importe < 0
        ? colores.gasto
        : importe > 0
        ? colores.ingreso
        : colores.textoSuave;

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
                            formatearImporte(importe, conSigno: conSigno),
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
                        _FilaInteractiva(
                          detalle: m,
                          mostrarCategoria: false,
                          onTocar: onTocar,
                          onBorrar: onBorrar,
                        ),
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
  const _ListaPorFecha({
    super.key,
    required this.resumen,
    required this.onTocar,
    required this.onBorrar,
  });

  final ResumenPeriodo resumen;
  final ValueChanged<MovimientoDetalle> onTocar;
  final ValueChanged<Movimiento> onBorrar;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final dias = agruparPorDia(resumen.movimientos, cuentaId: resumen.cuentaId);

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
            Material(
              color: colores.tarjeta,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(18),
              child: Column(
                children: [
                  for (final (j, m) in dia.movimientos.indexed) ...[
                    if (j > 0) const Divider(indent: 64, endIndent: 14),
                    _FilaInteractiva(
                      detalle: m,
                      onTocar: onTocar,
                      onBorrar: onBorrar,
                    ),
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

class _Vacio extends StatelessWidget {
  const _Vacio({
    required this.icono,
    required this.titulo,
    required this.texto,
  });

  final IconData icono;
  final String titulo;
  final String texto;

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
              icono,
              size: 56,
              color: colores.textoSuave.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: TextStyle(color: colores.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}
