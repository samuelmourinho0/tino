import 'package:flutter/material.dart';

import 'widgets/barra_saldo.dart';
import 'widgets/botones_principales.dart';
import 'widgets/cabecera_inicio.dart';
import 'widgets/deslizador_periodo.dart';
import 'widgets/zona_anillo.dart';

/// Pantalla principal.
///
/// Estructura (de arriba abajo): cabecera, anillo con categorías (ocupa todo
/// el hueco que sobra), saldo y botones − / +.
class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
