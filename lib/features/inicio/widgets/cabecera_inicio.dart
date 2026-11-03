import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/periodo.dart';
import '../../../data/repositories/ajustes_repository.dart';
import '../../../providers/datos_providers.dart';
import '../../../providers/periodo_providers.dart';
import '../../../providers/presupuestos_providers.dart';
import '../../../widgets/marca_tino.dart';
import 'chip_cuenta.dart';
import 'menu_principal.dart';
import 'selector_periodo.dart';

/// Parte superior de la pantalla principal.
///
///   [Cuenta ▾]        TINO      ◔  ☰
///   ‹          Octubre 2026 ▾          ›
///
/// ◔ enciende y apaga el modo presupuesto.
class CabeceraInicio extends StatelessWidget {
  const CabeceraInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: LayoutBuilder(
              builder: (context, restricciones) {
                // El selector de cuenta puede ocupar como mucho el hueco
                // que queda a la izquierda del logotipo.
                final anchoChip = (restricciones.maxWidth - 110) / 2;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    const MarcaTino(tamano: 19),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: anchoChip),
                        child: const ChipCuenta(),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _BotonPresupuesto(),
                          IconButton(
                            tooltip: 'Menú',
                            icon: const Icon(Icons.menu_rounded),
                            onPressed: () => mostrarMenuPrincipal(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 44, child: BarraPeriodo()),
        ],
      ),
    );
  }
}

/// Interruptor del modo presupuesto. Solo tiene sentido viendo un mes:
/// si estás en otro periodo, al encenderlo salta al mes.
class _BotonPresupuesto extends ConsumerWidget {
  const _BotonPresupuesto();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activo = ref.watch(mesPresupuestoProvider) != null;
    final primario = Theme.of(context).colorScheme.primary;

    void alternar() {
      HapticFeedback.selectionClick();
      if (!activo && ref.read(periodoProvider).tipo != TipoPeriodo.mes) {
        ref.read(periodoProvider.notifier).cambiarTipo(TipoPeriodo.mes);
      }
      ref
          .read(ajustesRepositoryProvider)
          .guardar(ClavesAjustes.modoPresupuesto, activo ? '0' : '1');
    }

    return Semantics(
      toggled: activo,
      child: IconButton(
        tooltip: 'Modo presupuesto',
        isSelected: activo,
        onPressed: alternar,
        style: IconButton.styleFrom(
          foregroundColor: activo ? primario : null,
          backgroundColor: activo
              ? primario.withValues(alpha: 0.14)
              : Colors.transparent,
        ),
        icon: AnimatedRotation(
          // Un cuarto de vuelta al encenderlo, como si el anillo girara.
          turns: activo ? 0.25 : 0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: const Icon(Icons.donut_large_rounded),
        ),
      ),
    );
  }
}
