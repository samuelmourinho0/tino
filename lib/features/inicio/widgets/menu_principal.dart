import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/colores_tino.dart';

/// Menú del botón ☰ de la pantalla principal. En las próximas fases se
/// irán añadiendo los ajustes.
Future<void> mostrarMenuPrincipal(BuildContext context) async {
  // La hoja devuelve la ruta elegida y se navega después de cerrarla.
  final ruta = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _MenuPrincipal(),
  );
  if (ruta != null && context.mounted) context.push(ruta);
}

class _MenuPrincipal extends StatelessWidget {
  const _MenuPrincipal();

  static const _opciones = [
    (
      Icons.swap_horiz_rounded,
      'Nueva transferencia',
      'Mover dinero entre tus cuentas',
      '/nuevo?tipo=transferencia',
    ),
    (
      Icons.insights_rounded,
      'Estadísticas',
      'Comparativas, evolución y medias',
      '/estadisticas',
    ),
    (
      Icons.donut_large_rounded,
      'Presupuestos',
      'Límites al mes y avisos al 80 %',
      '/presupuestos',
    ),
    (
      Icons.event_repeat_rounded,
      'Recurrentes',
      'Nómina, suscripciones, ahorro…',
      '/recurrentes',
    ),
    (
      Icons.account_balance_wallet_rounded,
      'Cuentas',
      'Saldos, crear, ordenar y archivar',
      '/cuentas',
    ),
    (
      Icons.category_rounded,
      'Categorías',
      'Iconos, colores y orden del anillo',
      '/categorias',
    ),
    (
      Icons.contactless_rounded,
      'Avisos de Apple Pay',
      'Te avisa al pagar para que lo apuntes',
      '/avisos',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final primario = Theme.of(context).colorScheme.primary;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: 12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (icono, titulo, detalle, ruta) in _opciones)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 2,
              ),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: primario.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: primario),
              ),
              title: Text(
                titulo,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                detalle,
                style: TextStyle(color: colores.textoSuave),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colores.textoSuave,
              ),
              onTap: () => Navigator.pop(context, ruta),
            ),
        ],
      ),
    );
  }
}
