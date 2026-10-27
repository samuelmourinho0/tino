import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/iconos.dart';
import '../../../core/theme/colores_tino.dart';
import '../../../providers/datos_providers.dart';
import '../../../providers/periodo_providers.dart';
import '../../../widgets/marca_tino.dart';
import '../../../widgets/pulsable.dart';
import '../../../widgets/selectores.dart';
import 'menu_principal.dart';
import 'selector_periodo.dart';
import 'titulo_periodo.dart';

/// Parte superior de la pantalla principal.
///
///   [Cuenta ▾]        TINO        ☰
///   ‹          Octubre 2026 ▾          ›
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
                        child: const _ChipCuenta(),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: 'Menú',
                        icon: const Icon(Icons.menu_rounded),
                        onPressed: () => mostrarMenuPrincipal(context),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 44, child: _SelectorPeriodo()),
        ],
      ),
    );
  }
}

/// Cuenta por la que se filtra ("Todas" o una concreta).
class _ChipCuenta extends ConsumerWidget {
  const _ChipCuenta();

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

/// ‹ Octubre 2026 ▾ ›  — las flechas cambian de periodo y el título abre
/// la hoja para elegir día, semana, mes, año, todo o un rango.
class _SelectorPeriodo extends ConsumerWidget {
  const _SelectorPeriodo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = context.colores;
    final periodo = ref.watch(periodoProvider);
    final notifier = ref.read(periodoProvider.notifier);
    final navegable = periodo.esNavegable;

    Widget flecha(IconData icono, String tooltip, VoidCallback accion) {
      return AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: navegable ? 1 : 0,
        child: IconButton(
          tooltip: tooltip,
          icon: Icon(icono),
          color: colores.textoSuave,
          onPressed: navegable
              ? () {
                  HapticFeedback.selectionClick();
                  accion();
                }
              : null,
        ),
      );
    }

    return Row(
      children: [
        flecha(
          Icons.chevron_left_rounded,
          'Periodo anterior',
          notifier.anterior,
        ),
        Expanded(
          child: Semantics(
            button: true,
            label: 'Periodo: ${periodo.titulo()}. Cambiar',
            excludeSemantics: true,
            child: Pulsable(
              escala: 0.96,
              onTap: () => elegirPeriodo(context, ref),
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: TituloPeriodo(
                        periodo: periodo,
                        estilo: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: colores.textoSuave,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        flecha(
          Icons.chevron_right_rounded,
          'Periodo siguiente',
          notifier.siguiente,
        ),
      ],
    );
  }
}
