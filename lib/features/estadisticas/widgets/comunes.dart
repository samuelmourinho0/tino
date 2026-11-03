import 'package:flutter/material.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../data/models/estadisticas.dart';

/// Título de sección en mayúsculas pequeñas ("RESUMEN"), como en el resto
/// de la app, con una línea opcional debajo.
class TituloBloque extends StatelessWidget {
  const TituloBloque(this.texto, {super.key, this.detalle});

  final String texto;
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              texto.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: colores.textoSuave,
              ),
            ),
          ),
          if (detalle != null) ...[
            const SizedBox(height: 2),
            Text(
              detalle!,
              style: TextStyle(fontSize: 13, color: colores.textoSuave),
            ),
          ],
        ],
      ),
    );
  }
}

/// Fondo de tarjeta con esquinas redondeadas.
class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.colores.tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

/// "↑ 45,00 € · +19 %" frente al periodo anterior.
///
/// El color dice si el cambio es bueno (verde) o malo (ámbar, el color de
/// aviso): en los gastos subir es malo; en los ingresos y el balance,
/// bueno. Sin el % si el anterior era 0.
class TextoDiferencia extends StatelessWidget {
  const TextoDiferencia({
    super.key,
    required this.diferencia,
    required this.subirEsBueno,
    this.conPorcentaje = true,
    this.tamano = 13,
  });

  final Diferencia diferencia;
  final bool subirEsBueno;
  final bool conPorcentaje;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final d = diferencia;
    final porcentaje = d.porcentaje;

    if (d.centimos == 0) {
      return Text(
        'Igual que antes',
        maxLines: 1,
        style: TextStyle(fontSize: tamano, color: colores.textoSuave),
      );
    }

    final bueno = d.sube == subirEsBueno;
    final color = bueno ? colores.ingreso : colores.aviso;
    final texto = [
      formatearImporte(d.centimos.abs()),
      if (conPorcentaje && porcentaje != null) formatearPorcentaje(porcentaje),
    ].join(' · ');

    return Semantics(
      container: true,
      label:
          '${d.sube ? 'Sube' : 'Baja'} ${formatearImporte(d.centimos.abs())}'
          '${porcentaje == null ? '' : ', ${formatearPorcentaje(porcentaje)}'}'
          ' respecto al periodo anterior',
      excludeSemantics: true,
      // FittedBox: si no cabe, se encoge en vez de cortarse.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              d.sube
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: tamano + 1,
              color: color,
            ),
            const SizedBox(width: 2),
            Text(
              texto,
              maxLines: 1,
              style: TextStyle(
                fontSize: tamano,
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
