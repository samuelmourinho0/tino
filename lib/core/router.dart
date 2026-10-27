import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/database/app_database.dart';
import '../features/gestion/categorias_screen.dart';
import '../features/gestion/cuentas_screen.dart';
import '../features/gestion/editar_categoria_screen.dart';
import '../features/gestion/editar_cuenta_screen.dart';
import '../features/inicio/inicio_screen.dart';
import '../features/movimientos/movimientos_screen.dart';
import '../features/nuevo_movimiento/nuevo_movimiento_screen.dart';

/// Rutas de la app.
///
/// Con go_router cada pantalla tiene una dirección, como en una web. Eso es
/// lo que permitirá en la fase 6 abrir tino://nuevo?categoria=Ocio desde un
/// Atajo de iOS.
///
/// Las rutas van anidadas bajo '/': si se abre /nuevo directamente, debajo
/// queda la pantalla principal y al cerrar se vuelve a ella.
final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const InicioScreen(),
      routes: [
        // /nuevo?tipo=gasto|ingreso|transferencia&categoriaId=3
        // /nuevo?categoria=Ocio  (por nombre)
        // /nuevo?duplicar=12  → copia del movimiento 12 con fecha de hoy
        GoRoute(
          path: 'nuevo',
          pageBuilder: (context, state) {
            final parametros = state.uri.queryParameters;
            return _deslizarDesdeAbajo(
              state,
              NuevoMovimientoScreen(
                tipoInicial: switch (parametros['tipo']) {
                  'ingreso' => TipoMovimiento.ingreso,
                  'transferencia' => TipoMovimiento.transferencia,
                  _ => TipoMovimiento.gasto,
                },
                categoriaId: int.tryParse(parametros['categoriaId'] ?? ''),
                categoriaNombre: parametros['categoria'],
                duplicarId: int.tryParse(parametros['duplicar'] ?? ''),
              ),
            );
          },
        ),
        // /movimiento/12 → editar el movimiento 12
        GoRoute(
          path: 'movimiento/:id',
          pageBuilder: (context, state) => _deslizarDesdeAbajo(
            state,
            NuevoMovimientoScreen(
              editarId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ),
        GoRoute(
          path: 'movimientos',
          builder: (context, state) => const MovimientosScreen(),
        ),
        // Gestión. "nueva" va antes que ":id" para que no se tome como id.
        GoRoute(
          path: 'cuentas',
          builder: (context, state) => const CuentasScreen(),
          routes: [
            GoRoute(
              path: 'nueva',
              builder: (context, state) => const EditarCuentaScreen(),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) => EditarCuentaScreen(
                cuentaId: int.parse(state.pathParameters['id']!),
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'categorias',
          builder: (context, state) => const CategoriasScreen(),
          routes: [
            GoRoute(
              path: 'nueva',
              builder: (context, state) => EditarCategoriaScreen(
                tipoInicial: state.uri.queryParameters['tipo'] == 'ingreso'
                    ? TipoCategoria.ingreso
                    : TipoCategoria.gasto,
              ),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) => EditarCategoriaScreen(
                categoriaId: int.parse(state.pathParameters['id']!),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// La pantalla de añadir sube desde abajo, rápida (280 ms), como una hoja
/// de iOS. Es más ágil que la transición estándar de pantalla completa.
CustomTransitionPage<void> _deslizarDesdeAbajo(
  GoRouterState state,
  Widget hijo,
) {
  return CustomTransitionPage(
    key: state.pageKey,
    fullscreenDialog: true,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: hijo,
    transitionsBuilder: (context, animacion, _, child) => SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(
          parent: animacion,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        ),
      ),
      child: child,
    ),
  );
}
