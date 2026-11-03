import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/recurrentes_providers.dart';
import '../recurrentes/widgets/hoja_revision.dart';
import 'widgets/barra_saldo.dart';
import 'widgets/botones_principales.dart';
import 'widgets/cabecera_inicio.dart';
import 'widgets/deslizador_periodo.dart';
import 'widgets/zona_anillo.dart';

/// Pantalla principal.
///
/// Estructura (de arriba abajo): cabecera, anillo con categorías (ocupa todo
/// el hueco que sobra), saldo y botones − / +.
///
/// Además, si los recurrentes han apuntado algo solo, en cuanto esta
/// pantalla está a la vista abre la hoja para revisarlo.
class InicioScreen extends ConsumerStatefulWidget {
  const InicioScreen({super.key});

  @override
  ConsumerState<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends ConsumerState<InicioScreen> {
  /// Movimientos que ya se han enseñado en la hoja (para no abrirla dos
  /// veces con lo mismo mientras la base de datos confirma el cambio).
  final Set<int> _mostrados = {};

  void _revisarSiHaceFalta() {
    // isCurrentOf: true si no hay otra pantalla ni hoja por encima. Además
    // hace que este build se repita cuando eso cambie (al volver aquí).
    final aLaVista = ModalRoute.isCurrentOf(context) ?? true;
    final pendientes = ref.watch(porRevisarProvider).value ?? const [];
    final nuevos = [
      for (final d in pendientes)
        if (!_mostrados.contains(d.movimiento.id)) d.movimiento.id,
    ];
    if (!aLaVista || nuevos.isEmpty) return;

    _mostrados.addAll(nuevos);
    // No se puede abrir una hoja en mitad de un build: se espera al final
    // de este fotograma.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) mostrarRevisionRecurrentes(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    _revisarSiHaceFalta();
    return const Scaffold(
      // SafeArea aparta el contenido de la isla dinámica / notch y de la
      // barra de inicio. `minimum` deja al menos 12 pt abajo en iPhones con
      // botón de inicio (SE), que no tienen margen inferior.
      body: SafeArea(
        minimum: EdgeInsets.only(bottom: 12),
        child: Column(
          children: [
            CabeceraInicio(),
            // Deslizar a izquierda/derecha sobre el anillo cambia de periodo.
            Expanded(child: DeslizadorPeriodo(child: ZonaAnillo())),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: BarraSaldo(),
            ),
            SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: BotonesPrincipales(),
            ),
          ],
        ),
      ),
    );
  }
}
