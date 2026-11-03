import 'package:flutter/material.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../core/utils/fechas.dart';
import '../../../data/database/app_database.dart';
import '../../../data/models/movimiento_detalle.dart';
import '../../../widgets/icono_circular.dart';

/// Una fila de la lista de movimientos.
///
/// Con [mostrarCategoria] (lista por fecha) lleva el icono y el nombre de la
/// categoría; sin él (dentro de un grupo de categoría) lleva la fecha.
class FilaMovimiento extends StatelessWidget {
  const FilaMovimiento({
    super.key,
    required this.detalle,
    this.mostrarCategoria = true,
    this.cuentaReferenciaId,
  });

  final MovimientoDetalle detalle;
  final bool mostrarCategoria;

  /// Cuenta desde la que se mira (la del filtro de la pantalla principal).
  /// Una transferencia que sale de ella se ve en negativo y en el color de
  /// los gastos, y una que llega, en positivo y en el de los ingresos, con
  /// el nombre de la otra cuenta. Sin filtro se muestra sin signo.
  final int? cuentaReferenciaId;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final m = detalle.movimiento;
    final categoria = detalle.categoria;
    final esTransferencia = detalle.tipo == TipoMovimiento.transferencia;
    // Con signo: gastos e ingresos siempre; transferencias, con filtro.
    final efecto = detalle.efectoEnSaldo(cuentaId: cuentaReferenciaId);
    final conSigno = !esTransferencia || efecto != 0;

    final titulo = mostrarCategoria
        ? (categoria?.nombre ?? 'Transferencia')
        : etiquetaDiaLarga(m.fecha);
    final destino = detalle.cuentaDestino?.nombre ?? '?';
    final cuentas = !esTransferencia
        ? detalle.cuenta.nombre
        : efecto > 0
        ? 'Desde ${detalle.cuenta.nombre}'
        : efecto < 0
        ? 'A $destino'
        : '${detalle.cuenta.nombre} → $destino';
    final subtitulo = [if (m.nota.isNotEmpty) m.nota, cuentas].join(' · ');

    final color = !conSigno
        ? colores.transferencia
        : (efecto < 0 ? colores.gasto : colores.ingreso);
    final importe = conSigno ? efecto : m.importe;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 58),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            if (mostrarCategoria) ...[
              IconoCircular(
                icono: categoria?.icono ?? 'transferencia',
                color: categoria != null
                    ? Color(categoria.color)
                    : colores.transferencia,
                tamano: 38,
              ),
              const SizedBox(width: 12),
            ],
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
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      // Los apuntados por un recurrente llevan su icono.
                      if (m.recurrenteId != null) ...[
                        Icon(
                          Icons.event_repeat_rounded,
                          size: 14,
                          color: colores.textoSuave,
                          semanticLabel: 'Recurrente',
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          subtitulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: colores.textoSuave,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              formatearImporte(importe, conSigno: conSigno),
              style: TextStyle(
                fontSize: 15,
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
