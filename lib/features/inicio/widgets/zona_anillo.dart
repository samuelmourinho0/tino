import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../data/database/app_database.dart';
import '../../../data/models/resumen_periodo.dart';
import '../../../providers/datos_providers.dart';
import '../../../providers/periodo_providers.dart';
import '../../../widgets/icono_circular.dart';
import '../../../widgets/pulsable.dart';
import '../../nuevo_movimiento/widgets/selectores.dart';
import '../disposicion_anillo.dart';
import 'anillo_gastos.dart';

/// Zona central de la pantalla principal: el anillo y, alrededor, los
/// iconos de las categorías de gasto. Ocupa todo el espacio que le dejen.
class ZonaAnillo extends ConsumerWidget {
  const ZonaAnillo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias = ref.watch(categoriasDeTipoProvider(TipoCategoria.gasto));
    final resumen = ref.watch(resumenPeriodoProvider);
    final gastoPorCategoria = resumen?.gastoPorCategoria ?? const <int, int>{};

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
              child: AnilloGastos(
                radio: d.radioAnillo,
                grosor: d.grosorAnillo,
                secciones: _secciones(categorias, resumen),
                ingresos: resumen?.ingresos ?? 0,
                gastos: resumen?.gastos ?? 0,
                onTap: () => context.push('/movimientos'),
              ),
            ),
            for (final (i, categoria) in visibles.indexed)
              colocar(
                i,
                ValueKey(categoria.id),
                _BotonCategoria(
                  categoria: categoria,
                  tieneGasto: (gastoPorCategoria[categoria.id] ?? 0) > 0,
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
  /// Si hay gasto en alguna categoría archivada, se añade al final.
  static List<SeccionAnillo> _secciones(
    List<Categoria> categorias,
    ResumenPeriodo? resumen,
  ) {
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
    required this.onTap,
  });

  final Categoria categoria;
  final bool tieneGasto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: categoria.nombre,
      preferBelow: false,
      child: Semantics(
        button: true,
        label: 'Apuntar gasto en ${categoria.nombre}',
        excludeSemantics: true,
        child: Pulsable(
          escala: 0.86,
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, r) => IconoCircular(
              icono: categoria.icono,
              color: Color(categoria.color),
              tamano: r.maxWidth,
              relleno: tieneGasto,
            ),
          ),
        ),
      ),
    );
  }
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
