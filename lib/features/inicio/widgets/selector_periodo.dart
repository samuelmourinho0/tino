import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../data/models/periodo.dart';
import '../../../providers/periodo_providers.dart';
import '../../../widgets/pulsable.dart';
import 'titulo_periodo.dart';

/// Abre la hoja para elegir el tipo de periodo. Si se elige "Rango…",
/// después abre el calendario para marcar las dos fechas.
Future<void> elegirPeriodo(BuildContext context, WidgetRef ref) async {
  final pedirRango = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _HojaPeriodo(),
  );
  if (pedirRango != true || !context.mounted) return;

  final actual = ref.read(periodoProvider);
  final hoy = DateTime.now();
  final rango = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2000),
    lastDate: DateTime(hoy.year + 5, 12, 31),
    currentDate: hoy,
    helpText: 'Elige el rango',
    saveText: 'Aceptar',
    initialDateRange: actual.tipo == TipoPeriodo.personalizado
        ? DateTimeRange(
            start: actual.inicio!,
            end: DateTime(
              actual.fin!.year,
              actual.fin!.month,
              actual.fin!.day - 1,
            ),
          )
        : null,
  );
  if (rango != null) {
    ref
        .read(periodoProvider.notifier)
        .cambiar(Periodo.rango(rango.start, rango.end));
  }
}

class _HojaPeriodo extends ConsumerWidget {
  const _HojaPeriodo();

  static const _opciones = [
    (TipoPeriodo.dia, 'Día', Icons.today_rounded),
    (TipoPeriodo.semana, 'Semana', Icons.view_week_rounded),
    (TipoPeriodo.mes, 'Mes', Icons.calendar_month_rounded),
    (TipoPeriodo.anio, 'Año', Icons.event_note_rounded),
    (TipoPeriodo.todo, 'Todo', Icons.all_inclusive_rounded),
    (TipoPeriodo.personalizado, 'Rango…', Icons.date_range_rounded),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodo = ref.watch(periodoProvider);
    final notifier = ref.read(periodoProvider.notifier);
    final verHoy = periodo.esNavegable && !periodo.contiene(DateTime.now());

    void elegir(TipoPeriodo tipo) {
      HapticFeedback.selectionClick();
      if (tipo == TipoPeriodo.personalizado) {
        Navigator.pop(context, true); // el calendario se abre después
        return;
      }
      notifier.cambiarTipo(tipo);
      Navigator.pop(context);
    }

    Widget fila(int desde) => Row(
      children: [
        for (var i = desde; i < desde + 3; i++) ...[
          if (i > desde) const SizedBox(width: 8),
          Expanded(
            child: _OpcionPeriodo(
              texto: _opciones[i].$2,
              icono: _opciones[i].$3,
              seleccionada: periodo.tipo == _opciones[i].$1,
              onTap: () => elegir(_opciones[i].$1),
            ),
          ),
        ],
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Periodo',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: context.colores.textoSuave,
              ),
            ),
          ),
          fila(0),
          const SizedBox(height: 8),
          fila(3),
          if (verHoy) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: () {
                notifier.irAHoy();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Volver a hoy'),
            ),
          ],
        ],
      ),
    );
  }
}

class _OpcionPeriodo extends StatelessWidget {
  const _OpcionPeriodo({
    required this.texto,
    required this.icono,
    required this.seleccionada,
    required this.onTap,
  });

  final String texto;
  final IconData icono;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primario = Theme.of(context).colorScheme.primary;
    final colores = context.colores;
    return Semantics(
      button: true,
      selected: seleccionada,
      label: texto,
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: seleccionada ? primario : colores.fondo,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icono, color: seleccionada ? Colors.white : primario),
              const SizedBox(height: 4),
              Text(
                texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: seleccionada ? Colors.white : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ‹ Octubre 2026 ▾ ›  — las flechas cambian de periodo y el título abre
/// la hoja para elegir día, semana, mes, año, todo o un rango.
///
/// Se usa en la pantalla principal y en la de estadísticas (el mismo
/// periodoProvider).
class BarraPeriodo extends ConsumerWidget {
  const BarraPeriodo({super.key});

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
