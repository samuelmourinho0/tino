import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/dinero.dart';
import '../../../core/utils/fechas.dart';
import '../../../data/database/app_database.dart';
import '../../../data/models/movimiento_detalle.dart';
import '../../../data/repositories/movimientos_repository.dart';
import '../../../providers/datos_providers.dart';
import '../../../widgets/icono_circular.dart';

enum _Accion { editar, duplicar, borrar }

/// Borra un movimiento y muestra un aviso con "Deshacer" que lo devuelve
/// tal cual estaba (mismo id, misma fecha…).
///
/// Recibe el messenger y el repositorio ya obtenidos (y no un context)
/// porque a menudo se llama justo cuando la pantalla se está cerrando.
Future<void> borrarConDeshacer({
  required ScaffoldMessengerState messenger,
  required MovimientosRepository repositorio,
  required Movimiento movimiento,
  EdgeInsets? margen,
  VoidCallback? alDeshacer,
}) async {
  await repositorio.borrar(movimiento.id);
  HapticFeedback.mediumImpact();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 4),
        margin: margen,
        content: const Text('Movimiento borrado'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () async {
            await repositorio.restaurar(movimiento);
            alDeshacer?.call();
          },
        ),
      ),
    );
}

/// Hoja con el detalle de un movimiento y sus acciones.
Future<void> mostrarAccionesMovimiento(
  BuildContext context,
  WidgetRef ref,
  MovimientoDetalle detalle,
) async {
  final accion = await showModalBottomSheet<_Accion>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _HojaAcciones(detalle),
  );
  if (accion == null || !context.mounted) return;

  final id = detalle.movimiento.id;
  switch (accion) {
    case _Accion.editar:
      context.push('/movimiento/$id');
    case _Accion.duplicar:
      context.push('/nuevo?duplicar=$id');
    case _Accion.borrar:
      await borrarConDeshacer(
        messenger: ScaffoldMessenger.of(context),
        repositorio: ref.read(movimientosRepositoryProvider),
        movimiento: detalle.movimiento,
      );
  }
}

class _HojaAcciones extends StatelessWidget {
  const _HojaAcciones(this.detalle);

  final MovimientoDetalle detalle;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final m = detalle.movimiento;
    final categoria = detalle.categoria;
    final color = categoria != null
        ? Color(categoria.color)
        : colores.transferencia;
    final (colorImporte, importe) = switch (detalle.tipo) {
      TipoMovimiento.gasto => (colores.gasto, -m.importe),
      TipoMovimiento.ingreso => (colores.ingreso, m.importe),
      TipoMovimiento.transferencia => (colores.transferencia, m.importe),
    };

    Widget accion(
      _Accion valor,
      IconData icono,
      String texto, {
      String? detalle,
      Color? colorAccion,
    }) {
      return ListTile(
        minTileHeight: 52,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        leading: Icon(
          icono,
          color: colorAccion ?? Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          texto,
          style: TextStyle(fontWeight: FontWeight.w600, color: colorAccion),
        ),
        subtitle: detalle == null ? null : Text(detalle),
        onTap: () => Navigator.pop(context, valor),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: 12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Resumen del movimiento.
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                IconoCircular(
                  icono: categoria?.icono ?? 'transferencia',
                  color: color,
                  tamano: 48,
                  relleno: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoria?.nombre ?? 'Transferencia',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        etiquetaDiaLarga(m.fecha),
                        style: TextStyle(color: colores.textoSuave),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatearImporte(
                        importe,
                        conSigno: detalle.tipo != TipoMovimiento.transferencia,
                      ),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: colorImporte,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colores.fondo,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Dato(
                    icono: Icons.account_balance_wallet_outlined,
                    texto: detalle.cuentaDestino == null
                        ? detalle.cuenta.nombre
                        : '${detalle.cuenta.nombre} → ${detalle.cuentaDestino!.nombre}',
                  ),
                  if (m.nota.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _Dato(icono: Icons.edit_note_rounded, texto: m.nota),
                  ],
                ],
              ),
            ),
          ),
          accion(_Accion.editar, Icons.edit_rounded, 'Editar'),
          accion(
            _Accion.duplicar,
            Icons.copy_rounded,
            'Duplicar',
            detalle: 'Crea una copia con la fecha de hoy',
          ),
          accion(
            _Accion.borrar,
            Icons.delete_outline_rounded,
            'Borrar',
            colorAccion: colores.gasto,
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 18, color: colores.textoSuave),
        const SizedBox(width: 8),
        Expanded(child: Text(texto)),
      ],
    );
  }
}
