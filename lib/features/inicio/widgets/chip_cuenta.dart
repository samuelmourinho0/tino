import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/iconos.dart';
import '../../../core/theme/colores_tino.dart';
import '../../../providers/datos_providers.dart';
import '../../../providers/periodo_providers.dart';
import '../../../widgets/pulsable.dart';
import '../../../widgets/selectores.dart';

/// Cuenta por la que se filtra ("Todas" o una concreta).
///
/// La usan la pantalla principal y la de estadísticas: las dos leen y
/// cambian el mismo cuentaFiltroProvider.
class ChipCuenta extends ConsumerWidget {
  const ChipCuenta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = context.colores;
    final cuentaId = ref.watch(cuentaFiltroProvider);
    final cuentas = ref.watch(cuentasProvider).value ?? const [];
    final cuenta = cuentas.where((c) => c.id == cuentaId).firstOrNull;
    final nombre = cuenta?.nombre ?? 'Todas';

    Future<void> elegir() async {
      final eleccion = await mostrarFiltroCuenta(
        context,
        seleccionadaId: cuentaId,
      );
      if (eleccion != null) {
        ref.read(cuentaFiltroProvider.notifier).seleccionar(eleccion.cuentaId);
      }
    }

    return Semantics(
      button: true,
      label: 'Cuenta: ${cuenta?.nombre ?? 'todas las cuentas'}. Cambiar',
      excludeSemantics: true,
      child: Pulsable(
        onTap: elegir,
        // 44 pt de alto para tocar; la píldora visible es algo menor.
        child: SizedBox(
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.fromLTRB(10, 7, 6, 7),
              decoration: BoxDecoration(
                color: cuenta == null
                    ? colores.tarjeta
                    : Color(cuenta.color).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: cuenta == null ? colores.borde : Colors.transparent,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cuenta == null
                        ? Icons.account_balance_wallet_rounded
                        : iconoDe(cuenta.icono),
                    size: 17,
                    color: cuenta == null
                        ? colores.textoSuave
                        : Color(cuenta.color),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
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
        ),
      ),
    );
  }
}
