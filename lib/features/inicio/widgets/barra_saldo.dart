import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../providers/periodo_providers.dart';
import '../../../widgets/importe_animado.dart';
import '../../../widgets/pulsable.dart';

/// Saldo del periodo (ingresos − gastos). Al tocarla abre la lista.
class BarraSaldo extends ConsumerWidget {
  const BarraSaldo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = context.colores;
    final saldo = ref.watch(resumenPeriodoProvider)?.saldo ?? 0;

    return Semantics(
      button: true,
      label: 'Saldo del periodo: ${formatearImporte(saldo)}. Ver movimientos',
      excludeSemantics: true,
      child: Pulsable(
        escala: 0.98,
        onTap: () => context.push('/movimientos'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
          decoration: BoxDecoration(
            color: colores.tarjeta,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colores.borde),
          ),
          child: Row(
            children: [
              Text(
                'Saldo',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: colores.textoSuave,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ImporteAnimado(
                      saldo,
                      conSigno: true,
                      estilo: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: saldo < 0 ? colores.gasto : colores.ingreso,
                      ),
                    ),
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colores.textoSuave),
            ],
          ),
        ),
      ),
    );
  }
}
