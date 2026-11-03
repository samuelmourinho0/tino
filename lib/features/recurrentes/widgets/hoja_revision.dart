import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../core/utils/fechas.dart';
import '../../../data/database/app_database.dart';
import '../../../data/models/movimiento_detalle.dart';
import '../../../providers/datos_providers.dart';
import '../../../providers/recurrentes_providers.dart';
import '../../../widgets/icono_circular.dart';

/// Hoja con los movimientos que los recurrentes acaban de apuntar solos.
/// Tocar uno lo abre para cambiarlo (la nómina de este mes fue de 512 €);
/// "Saltar" lo borra solo este mes.
///
/// Al cerrarla se dan por revisados y no vuelve a salir.
Future<void> mostrarRevisionRecurrentes(
  BuildContext context,
  WidgetRef ref,
) async {
  final repositorio = ref.read(recurrentesRepositoryProvider);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _HojaRevision(),
  );
  await repositorio.marcarRevisados();
}

class _HojaRevision extends ConsumerStatefulWidget {
  const _HojaRevision();

  @override
  ConsumerState<_HojaRevision> createState() => _HojaRevisionState();
}

class _HojaRevisionState extends ConsumerState<_HojaRevision> {
  /// Los saltados desde aquí: ya no están en la base de datos, pero se
  /// siguen viendo (tachados) por si quieres deshacerlo.
  final Map<int, MovimientoDetalle> _saltados = {};

  /// Última lista recibida, para no parpadear mientras llega la nueva.
  List<MovimientoDetalle> _ultimos = const [];

  Future<void> _saltar(MovimientoDetalle detalle) async {
    HapticFeedback.mediumImpact();
    setState(() => _saltados[detalle.movimiento.id] = detalle);
    await ref.read(movimientosRepositoryProvider).borrar(detalle.movimiento.id);
  }

  Future<void> _deshacer(MovimientoDetalle detalle) async {
    HapticFeedback.selectionClick();
    await ref.read(movimientosRepositoryProvider).restaurar(detalle.movimiento);
    if (mounted) setState(() => _saltados.remove(detalle.movimiento.id));
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final media = MediaQuery.of(context);
    _ultimos = ref.watch(porRevisarProvider).value ?? _ultimos;

    // Los que siguen ahí y los saltados, por fecha (del más antiguo al más
    // reciente) y en el orden en que se apuntaron.
    final filas =
        <int, MovimientoDetalle>{
          for (final d in _ultimos) d.movimiento.id: d,
          ..._saltados,
        }.values.toList()..sort((a, b) {
          final porFecha = a.movimiento.fecha.compareTo(b.movimiento.fecha);
          return porFecha != 0
              ? porFecha
              : a.movimiento.id.compareTo(b.movimiento.id);
        });
    final apuntados = filas.length - _saltados.length;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.event_repeat_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        apuntados == 1
                            ? 'Se ha apuntado 1 recurrente'
                            : 'Se han apuntado $apuntados recurrentes',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Toca uno para cambiarlo o sáltalo este mes.',
                        style: TextStyle(
                          fontSize: 13,
                          color: colores.textoSuave,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final d in filas)
                  _FilaRevision(
                    key: ValueKey(d.movimiento.id),
                    detalle: d,
                    saltado: _saltados.containsKey(d.movimiento.id),
                    onEditar: () =>
                        context.push('/movimiento/${d.movimiento.id}'),
                    onSaltar: () => _saltar(d),
                    onDeshacer: () => _deshacer(d),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 12 + media.padding.bottom),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Hecho'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaRevision extends StatelessWidget {
  const _FilaRevision({
    super.key,
    required this.detalle,
    required this.saltado,
    required this.onEditar,
    required this.onSaltar,
    required this.onDeshacer,
  });

  final MovimientoDetalle detalle;
  final bool saltado;
  final VoidCallback onEditar;
  final VoidCallback onSaltar;
  final VoidCallback onDeshacer;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final m = detalle.movimiento;
    final categoria = detalle.categoria;
    final (color, importe) = switch (detalle.tipo) {
      TipoMovimiento.gasto => (colores.gasto, -m.importe),
      TipoMovimiento.ingreso => (colores.ingreso, m.importe),
      TipoMovimiento.transferencia => (colores.transferencia, m.importe),
    };
    final cuentas = detalle.tipo == TipoMovimiento.transferencia
        ? '${detalle.cuenta.nombre} → ${detalle.cuentaDestino?.nombre ?? '?'}'
        : detalle.cuenta.nombre;
    final subtitulo = [
      etiquetaDiaCorta(m.fecha),
      if (m.nota.isNotEmpty) m.nota,
      cuentas,
    ].join(' · ');
    final titulo = categoria?.nombre ?? 'Transferencia';
    final cantidad = formatearImporte(
      importe,
      conSigno: detalle.tipo != TipoMovimiento.transferencia,
    );

    return Semantics(
      label: saltado
          ? '$titulo, $cantidad, saltado'
          : '$titulo, $cantidad, $subtitulo',
      child: InkWell(
        onTap: saltado ? null : onEditar,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: saltado ? 0.5 : 1,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
            child: Row(
              children: [
                IconoCircular(
                  icono: categoria?.icono ?? 'transferencia',
                  color: categoria != null
                      ? Color(categoria.color)
                      : colores.transferencia,
                  tamano: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        saltado ? 'Saltado este mes' : subtitulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: colores.textoSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  cantidad,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: color,
                    decoration: saltado ? TextDecoration.lineThrough : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                TextButton(
                  onPressed: saltado ? onDeshacer : onSaltar,
                  child: Text(saltado ? 'Deshacer' : 'Saltar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
