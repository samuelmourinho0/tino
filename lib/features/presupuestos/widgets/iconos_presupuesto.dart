import 'package:flutter/material.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../data/database/app_database.dart';
import '../../../widgets/icono_circular.dart';

/// Icono de un presupuesto: el de su categoría o, si agrupa varias, sus
/// iconos solapados (como las fotos de un grupo de chat). El global lleva
/// un icono propio.
class IconosPresupuesto extends StatelessWidget {
  const IconosPresupuesto({
    super.key,
    required this.categorias,
    this.tamano = 40,
  });

  /// Vacía = presupuesto global.
  final List<Categoria> categorias;
  final double tamano;

  /// Como mucho se ven tres; el resto se intuye.
  static const _maximo = 3;

  @override
  Widget build(BuildContext context) {
    if (categorias.isEmpty) {
      return IconoCircular(
        icono: 'cartera',
        color: Theme.of(context).colorScheme.primary,
        tamano: tamano,
        relleno: true,
      );
    }
    final visibles = categorias.take(_maximo).toList();
    final paso = tamano * 0.55;
    return SizedBox(
      width: tamano + paso * (visibles.length - 1),
      height: tamano,
      child: Stack(
        children: [
          for (final (i, c) in visibles.indexed)
            Positioned(
              left: paso * i,
              child: DecoratedBox(
                // Un borde del color de la tarjeta separa los solapados.
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colores.tarjeta, width: 2),
                ),
                child: IconoCircular(
                  icono: c.icono,
                  color: Color(c.color),
                  tamano: tamano - 4,
                  relleno: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
