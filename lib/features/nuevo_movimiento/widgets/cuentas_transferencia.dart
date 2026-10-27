import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../data/database/app_database.dart';
import '../../../widgets/icono_circular.dart';
import '../../../widgets/pulsable.dart';

/// "Desde [ABANCA] ⇄ A [Revolut]": las dos cuentas de una transferencia.
/// El botón del centro las intercambia.
class CuentasTransferencia extends StatelessWidget {
  const CuentasTransferencia({
    super.key,
    required this.origen,
    required this.destino,
    required this.onOrigen,
    required this.onDestino,
    required this.onIntercambiar,
  });

  final Cuenta? origen;
  final Cuenta? destino;
  final VoidCallback onOrigen;
  final VoidCallback onDestino;
  final VoidCallback onIntercambiar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PildoraCuenta(
            etiqueta: 'Desde',
            cuenta: origen,
            onTap: onOrigen,
          ),
        ),
        IconButton(
          tooltip: 'Intercambiar cuentas',
          icon: const Icon(Icons.swap_horiz_rounded),
          color: context.colores.transferencia,
          onPressed: () {
            HapticFeedback.selectionClick();
            onIntercambiar();
          },
        ),
        Expanded(
          child: _PildoraCuenta(
            etiqueta: 'A',
            cuenta: destino,
            onTap: onDestino,
          ),
        ),
      ],
    );
  }
}

class _PildoraCuenta extends StatelessWidget {
  const _PildoraCuenta({
    required this.etiqueta,
    required this.cuenta,
    required this.onTap,
  });

  final String etiqueta;
  final Cuenta? cuenta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final c = cuenta;
    return Semantics(
      button: true,
      label: '$etiqueta: ${c?.nombre ?? 'sin elegir'}. Cambiar',
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
          decoration: BoxDecoration(
            color: c == null
                ? colores.tarjeta
                : Color(c.color).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              if (c != null)
                IconoCircular(
                  icono: c.icono,
                  color: Color(c.color),
                  tamano: 32,
                  relleno: true,
                )
              else
                SizedBox.square(
                  dimension: 32,
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18,
                    color: colores.textoSuave,
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      etiqueta,
                      style: TextStyle(fontSize: 11, color: colores.textoSuave),
                    ),
                    Text(
                      c?.nombre ?? 'Elegir',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: colores.textoSuave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
