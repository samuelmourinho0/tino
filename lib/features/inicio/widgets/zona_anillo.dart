import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../data/database/app_database.dart';
import '../../../data/models/estado_presupuestos.dart';
import '../../../data/models/resumen_periodo.dart';
import '../../../providers/datos_providers.dart';
import '../../../providers/periodo_providers.dart';
import '../../../providers/presupuestos_providers.dart';
import '../../../widgets/icono_circular.dart';
import '../../../widgets/progreso_presupuesto.dart';
import '../../../widgets/pulsable.dart';
import '../../../widgets/selectores.dart';
import '../disposicion_anillo.dart';
import 'anillo_gastos.dart';
import 'anillo_presupuesto.dart';

/// Zona central de la pantalla principal: el anillo y, alrededor, los
/// iconos de las categorías de gasto. Ocupa todo el espacio que le dejen.
///
/// En modo presupuesto el anillo pasa a mostrar lo que queda del mes y
/// cada categoría con presupuesto lleva un arco y lo que le queda.
class ZonaAnillo extends ConsumerWidget {
  const ZonaAnillo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias = ref.watch(categoriasDeTipoProvider(TipoCategoria.gasto));
    final resumen = ref.watch(resumenPeriodoProvider);
    final gastoPorCategoria = resumen?.gastoPorCategoria ?? const <int, int>{};
    // Mes que se ve en modo presupuesto (null = modo normal).
    final mes = ref.watch(mesPresupuestoProvider);
    final presupuestos = mes == null
        ? null
        : ref.watch(resumenPresupuestosProvider(mes));

    // LayoutBuilder nos dice cuánto espacio hay de verdad (depende del
    // iPhone, de la isla dinámica, del tamaño de letra…) y a partir de ahí
    // se calcula todo. Nada de tamaños fijos.
    return LayoutBuilder(
      builder: (context, restricciones) {
        final d = DisposicionAnillo.calcular(
          restricciones.biggest,
          categorias.length,
        );
        final visibles = d.hayDesbordamiento
            ? categorias.take(d.posiciones.length - 1).toList()
            : categorias;

        Widget colocar(int indice, Key key, Widget hijo) {
          final posicion = d.posiciones[indice];
          // AnimatedPositioned: si cambia el número de categorías, los
          // iconos se deslizan a su nuevo sitio en vez de saltar.
          return AnimatedPositioned(
            key: key,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubic,
            left: posicion.dx - d.tamanoIcono / 2,
            top: posicion.dy - d.tamanoIcono / 2,
            width: d.tamanoIcono,
            height: d.tamanoIcono,
            child: _Aparicion(indice: indice, child: hijo),
          );
        }

        return Stack(
          children: [
            Positioned.fromRect(
              rect: Rect.fromCircle(center: d.centro, radius: d.radioAnillo),
              // Al cambiar de modo, un anillo se funde en el otro.
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                // StackFit.expand: los dos anillos ocupan todo el círculo
                // (por defecto se encogerían al tamaño del texto central).
                layoutBuilder: (actual, anteriores) => Stack(
                  fit: StackFit.expand,
                  children: [...anteriores, ?actual],
                ),
                transitionBuilder: (hijo, animacion) => FadeTransition(
                  opacity: animacion,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.94, end: 1.0).animate(animacion),
                    child: hijo,
                  ),
                ),
                child: mes == null
                    ? AnilloGastos(
                        key: const ValueKey('gastos'),
                        radio: d.radioAnillo,
                        grosor: d.grosorAnillo,
                        secciones: _secciones(
                          categorias,
                          resumen,
                          colorTransferencias: context.colores.neutro,
                        ),
                        ingresos: resumen?.ingresos ?? 0,
                        gastos: resumen?.gastos ?? 0,
                        transferencias: resumen?.transferenciasSalientes ?? 0,
                        onTap: () => context.push('/movimientos'),
                      )
                    : AnilloPresupuesto(
                        key: const ValueKey('presupuesto'),
                        radio: d.radioAnillo,
                        grosor: d.grosorAnillo,
                        estado: presupuestos?.total,
                        mes: mes,
                        onTap: () => context.push(
                          '/presupuestos?mes=${mes.year}-${mes.month}',
                        ),
                      ),
              ),
            ),
            for (final (i, categoria) in visibles.indexed)
              colocar(
                i,
                ValueKey(categoria.id),
                _BotonCategoria(
                  categoria: categoria,
                  tieneGasto: (gastoPorCategoria[categoria.id] ?? 0) > 0,
                  presupuesto: presupuestos?.porCategoria[categoria.id],
                  onTap: () => _apuntarEn(context, categoria.id),
                ),
              ),
            if (d.hayDesbordamiento)
              colocar(
                d.posiciones.length - 1,
                const ValueKey('mas'),
                _BotonMas(onTap: () => _elegirOtra(context)),
              ),
          ],
        );
      },
    );
  }

  /// Secciones del anillo en el orden de las categorías (como los iconos).
  /// Si hay gasto en alguna categoría archivada, se añade al final. Y la
  /// última, siempre, la de las transferencias que salen de la cuenta
  /// filtrada (0 con todas las cuentas: no se pinta).
  static List<SeccionAnillo> _secciones(
    List<Categoria> categorias,
    ResumenPeriodo? resumen, {
    required Color colorTransferencias,
  }) {
    final porCategoria = resumen?.gastoPorCategoria ?? const <int, int>{};
    final ids = {for (final c in categorias) c.id};
    final archivadas = <int, Categoria>{
      for (final m in resumen?.movimientos ?? const [])
        if (m.categoria != null &&
            m.tipo == TipoMovimiento.gasto &&
            !ids.contains(m.categoria!.id))
          m.categoria!.id: m.categoria!,
    };
    return [
      for (final c in [...categorias, ...archivadas.values])
        SeccionAnillo(color: Color(c.color), centimos: porCategoria[c.id] ?? 0),
      SeccionAnillo(
        color: colorTransferencias,
        centimos: resumen?.transferenciasSalientes ?? 0,
      ),
    ];
  }

  static void _apuntarEn(BuildContext context, int categoriaId) {
    HapticFeedback.selectionClick();
    context.push('/nuevo?tipo=gasto&categoriaId=$categoriaId');
  }

  static Future<void> _elegirOtra(BuildContext context) async {
    final categoria = await mostrarSelectorCategoria(
      context,
      tipo: TipoCategoria.gasto,
    );
    if (categoria != null && context.mounted) _apuntarEn(context, categoria.id);
  }
}

/// Icono de categoría alrededor del anillo. Relleno si hay gasto en ella
/// este periodo. Mantener pulsado muestra el nombre.
class _BotonCategoria extends StatelessWidget {
  const _BotonCategoria({
    required this.categoria,
    required this.tieneGasto,
    required this.presupuesto,
    required this.onTap,
  });

  final Categoria categoria;
  final bool tieneGasto;

  /// Solo en modo presupuesto y si la categoría tiene uno.
  final EstadoPresupuesto? presupuesto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = presupuesto;
    final queda = p == null
        ? null
        : (p.restante >= 0
              ? 'quedan ${formatearImporte(p.restante)} de '
                    '${formatearImporte(p.limite)}'
              : 'te has pasado ${formatearImporte(-p.restante)}');
    return Tooltip(
      message: queda == null
          ? categoria.nombre
          : '${p!.categorias.length > 1 ? p.nombre : categoria.nombre}: '
                '$queda',
      preferBelow: false,
      child: Semantics(
        button: true,
        label: [
          'Apuntar gasto en ${categoria.nombre}',
          if (queda != null) 'Presupuesto: $queda',
        ].join('. '),
        excludeSemantics: true,
        child: Pulsable(
          escala: 0.86,
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, r) => Stack(
              // La marca del presupuesto sobresale un poco del icono.
              clipBehavior: Clip.none,
              children: [
                IconoCircular(
                  icono: categoria.icono,
                  color: Color(categoria.color),
                  tamano: r.maxWidth,
                  relleno: tieneGasto,
                ),
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (hijo, animacion) => FadeTransition(
                      opacity: animacion,
                      child: ScaleTransition(scale: animacion, child: hijo),
                    ),
                    child: p == null
                        ? const SizedBox.expand()
                        : _MarcaPresupuesto(
                            key: const ValueKey('marca'),
                            estado: p,
                            tamano: r.maxWidth,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lo que se ve en cada categoría en modo presupuesto: un arco fino
/// alrededor (lo gastado) y una etiqueta abajo con lo que queda.
///
/// - Bien: verde.
/// - Desde el 80 %: ámbar con un triángulo de aviso.
/// - Pasado: rojo con un signo de exclamación y lo que te has pasado.
class _MarcaPresupuesto extends StatelessWidget {
  const _MarcaPresupuesto({
    super.key,
    required this.estado,
    required this.tamano,
  });

  final EstadoPresupuesto estado;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final color = colorNivel(context, estado.nivel);
    final letra = (tamano * 0.2).clamp(9.5, 11.5);
    final (fondo, texto, borde) = switch (estado.nivel) {
      NivelPresupuesto.bien => (colores.tarjeta, color, colores.borde),
      NivelPresupuesto.aviso => (color, Colors.black87, color),
      NivelPresupuesto.superado => (color, Colors.white, color),
    };

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          left: -4,
          top: -4,
          right: -4,
          bottom: -4,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: estado.proporcion.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, valor, _) => CustomPaint(
              painter: _PintorArco(
                valor: valor,
                color: color,
                pista: colores.pista,
              ),
            ),
          ),
        ),
        Positioned(
          left: -14,
          right: -14,
          bottom: -letra * 0.9,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(
                horizontal: letra * 0.5,
                vertical: 1,
              ),
              decoration: BoxDecoration(
                color: fondo,
                borderRadius: BorderRadius.circular(letra),
                border: Border.all(color: borde),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (estado.nivel != NivelPresupuesto.bien) ...[
                    Icon(iconoNivel(estado.nivel), size: letra, color: texto),
                    const SizedBox(width: 2),
                  ],
                  Text(
                    formatearEurosEnteros(estado.restante),
                    maxLines: 1,
                    // Ya va acotado por el tope de la app; aquí no puede
                    // crecer más o se pisaría con el icono de al lado.
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: letra,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: texto,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PintorArco extends CustomPainter {
  _PintorArco({required this.valor, required this.color, required this.pista});

  final double valor;
  final Color color;
  final Color pista;

  static const _grosor = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - _grosor / 2,
    );
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _grosor
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, pincel..color = pista);
    if (valor > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * valor,
        false,
        pincel..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorArco antes) =>
      antes.valor != valor || antes.color != color || antes.pista != pista;
}

/// Aparece cuando no caben todas las categorías alrededor del anillo.
class _BotonMas extends StatelessWidget {
  const _BotonMas({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Semantics(
      button: true,
      label: 'Más categorías',
      excludeSemantics: true,
      child: Pulsable(
        escala: 0.86,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colores.tarjeta,
            border: Border.all(color: colores.borde),
          ),
          child: Icon(Icons.more_horiz_rounded, color: colores.textoSuave),
        ),
      ),
    );
  }
}

/// Animación de entrada: cada icono crece con un pequeño rebote, un poco
/// después que el anterior.
class _Aparicion extends StatelessWidget {
  const _Aparicion({required this.indice, required this.child});

  final int indice;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 360 + 40 * indice),
      curve: Curves.easeOutBack,
      builder: (context, valor, hijo) => Transform.scale(
        scale: valor,
        child: Opacity(opacity: valor.clamp(0.0, 1.0), child: hijo),
      ),
      child: child,
    );
  }
}
