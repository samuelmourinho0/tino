import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../widgets/pulsable.dart';

/// Los dos botones grandes de abajo: "−" (gasto) y "+" (ingreso).
class BotonesPrincipales extends StatelessWidget {
  const BotonesPrincipales({super.key});

  /// Alto de los botones según la pantalla: 52 pt en un SE, 64 en un Pro Max.
  /// Es público para que el aviso de "Deshacer" se coloque justo encima.
  static double alto(BuildContext context) =>
      (MediaQuery.sizeOf(context).height * 0.068).clamp(52.0, 64.0);

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final altura = alto(context);
    return Row(
      children: [
        Expanded(
          child: _BotonGrande(
            icono: Icons.remove_rounded,
            texto: 'Gasto',
            etiqueta: 'Añadir gasto',
            color: colores.gasto,
            alto: altura,
            onTap: () => context.push('/nuevo?tipo=gasto'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _BotonGrande(
            icono: Icons.add_rounded,
            texto: 'Ingreso',
            etiqueta: 'Añadir ingreso',
            color: colores.ingreso,
            alto: altura,
            onTap: () => context.push('/nuevo?tipo=ingreso'),
          ),
        ),
      ],
    );
  }
}

class _BotonGrande extends StatelessWidget {
  const _BotonGrande({
    required this.icono,
    required this.texto,
    required this.etiqueta,
    required this.color,
    required this.alto,
    required this.onTap,
  });

  final IconData icono;
  final String texto;
  final String etiqueta;
  final Color color;
  final double alto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: etiqueta,
      excludeSemantics: true,
      child: Pulsable(
        escala: 0.95,
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          height: alto,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icono, color: Colors.white, size: alto * 0.5),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  texto,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
