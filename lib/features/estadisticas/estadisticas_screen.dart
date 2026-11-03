import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/colores_tino.dart';
import '../../data/models/periodo.dart';
import '../../data/models/vista_estadisticas.dart';
import '../../providers/estadisticas_providers.dart';
import '../../providers/periodo_providers.dart';
import '../inicio/widgets/chip_cuenta.dart';
import '../inicio/widgets/selector_periodo.dart';
import 'widgets/bloque_media_diaria.dart';
import 'widgets/bloque_resumen.dart';
import 'widgets/comunes.dart';
import 'widgets/grafico_evolucion.dart';

/// Estadísticas del periodo: resumen con comparativa, evolución de los
/// últimos 12 meses y media diaria.
///
/// El periodo y la cuenta son los mismos que en la pantalla principal (el
/// mismo estado de Riverpod): si aquí pasas a septiembre, al volver la
/// principal también está en septiembre.
class EstadisticasScreen extends ConsumerStatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  ConsumerState<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends ConsumerState<EstadisticasScreen> {
  // Lo último que se ha pintado de cada bloque. Al cambiar de periodo, las
  // consultas nuevas tardan unos milisegundos; mientras, se sigue viendo
  // lo anterior en vez de un parpadeo en blanco.
  ResumenEstadisticas? _resumen;
  EvolucionMensual? _evolucion;
  MediaDiariaEstadisticas? _media;

  @override
  Widget build(BuildContext context) {
    _resumen = ref.watch(resumenEstadisticasProvider) ?? _resumen;
    _evolucion = ref.watch(evolucionMensualProvider) ?? _evolucion;
    _media = ref.watch(mediaDiariaProvider) ?? _media;
    final periodo = ref.watch(periodoProvider);
    final resumen = _resumen;
    final evolucion = _evolucion;
    final media = _media;
    final cargando = resumen == null || evolucion == null || media == null;
    final vacio = resumen?.estaVacio ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        actions: [
          // El mismo selector de cuenta que en la principal.
          LayoutBuilder(
            builder: (context, _) => ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (MediaQuery.sizeOf(context).width - 110) / 2,
              ),
              child: const ChipCuenta(),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SizedBox(height: 44, child: BarraPeriodo()),
          ),
          Expanded(
            child: cargando
                ? const Center(child: CircularProgressIndicator.adaptive())
                : ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      if (vacio)
                        _SinMovimientos(periodo: periodo)
                      else
                        BloqueResumen(resumen: resumen),
                      // La evolución se enseña aunque este periodo esté
                      // vacío: los meses de alrededor pueden tener datos.
                      if (!evolucion.estaVacia)
                        GraficoEvolucion(
                          evolucion: evolucion,
                          onElegirMes: (mes) => ref
                              .read(periodoProvider.notifier)
                              .cambiar(Periodo.de(TipoPeriodo.mes, mes)),
                        ),
                      if (!vacio) BloqueMediaDiaria(datos: media),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SinMovimientos extends StatelessWidget {
  const _SinMovimientos({required this.periodo});

  final Periodo periodo;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Tarjeta(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.insights_rounded, size: 44, color: colores.textoSuave),
            const SizedBox(height: 12),
            Text(
              periodo.tipo == TipoPeriodo.todo
                  ? 'Aún no hay gastos ni ingresos'
                  : 'Sin gastos ni ingresos en ${periodo.titulo().toLowerCase()}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Apunta alguno con − y + en la pantalla principal, o cambia '
              'de periodo con las flechas de arriba.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colores.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}
