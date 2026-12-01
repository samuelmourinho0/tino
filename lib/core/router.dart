import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/database/app_database.dart';
import 'calculadora_abierta.dart';
import 'enlaces.dart';
import '../features/avisos/avisos_apple_pay_screen.dart';
import '../features/gestion/categorias_screen.dart';
import '../features/gestion/cuentas_screen.dart';
import '../features/gestion/editar_categoria_screen.dart';
import '../features/estadisticas/estadisticas_screen.dart';
import '../features/gestion/editar_cuenta_screen.dart';
import '../features/inicio/inicio_screen.dart';
import '../features/movimientos/movimientos_screen.dart';
import '../features/nuevo_movimiento/nuevo_movimiento_screen.dart';
import '../features/presupuestos/editar_presupuesto_screen.dart';
import '../features/presupuestos/presupuestos_screen.dart';
import '../features/recurrentes/editar_recurrente_screen.dart';
import '../features/recurrentes/recurrentes_screen.dart';

/// Mensajero de toda la app, para enseñar avisos breves (SnackBar) desde
/// fuera de una pantalla, como el router.
final mensajeroApp = GlobalKey<ScaffoldMessengerState>();

/// Rutas de la app.
///
/// Con go_router cada pantalla tiene una dirección, como en una web. Eso es
/// lo que permitirá en la fase 6 abrir tino://nuevo?categoria=Ocio desde un
/// Atajo de iOS.
///
/// Las rutas van anidadas bajo '/': si se abre /nuevo directamente, debajo
/// queda la pantalla principal y al cerrar se vuelve a ella.
final appRouter = GoRouter(
  // Enlaces tino://… (Atajos de iOS). iOS se los pasa enteros a Flutter
  // ("tino://nuevo?categoria=Ocio") y go_router solo mira el path, que aquí
  // está vacío: sin esto se abriría siempre la principal. Se traducen a la
  // ruta interna (/nuevo?categoria=Ocio). Las rutas normales no cambian.
  // Los avisos de Apple Pay que se tocan entran por aquí igual
  // (features/avisos/receptor_avisos.dart).
  redirect: (context, state) {
    final actual = _rutaActual();
    final vacia = CalculadoraAbierta.estaVacia;
    final aviso = avisoEnlaceIgnorado(
      state.uri,
      actual: actual,
      calculadoraVacia: vacia,
    );
    if (aviso != null) _avisoBreve(aviso);
    return rutaParaEnlace(state.uri, actual: actual, calculadoraVacia: vacia);
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const InicioScreen(),
      routes: [
        // /nuevo?tipo=gasto|ingreso|transferencia&categoriaId=3
        // /nuevo?categoria=Ocio  (por nombre)
        // /nuevo?duplicar=12  → copia del movimiento 12 con fecha de hoy
        // /nuevo?centimos=1250&nota=Mercadona&cuenta=ABANCA  (enlaces y
        //   avisos de Apple Pay; &importeNoValido=1 si traía uno que no vale)
        GoRoute(
          path: 'nuevo',
          pageBuilder: (context, state) {
            final parametros = state.uri.queryParameters;
            return _deslizarDesdeAbajo(
              state,
              NuevoMovimientoScreen(
                // Si un enlace sustituye una calculadora vacía, la página
                // es la misma (/nuevo); con esta clave la pantalla se crea
                // de nuevo con lo que trae el enlace.
                key: ValueKey(state.uri.toString()),
                tipoInicial: switch (parametros['tipo']) {
                  'ingreso' => TipoMovimiento.ingreso,
                  'transferencia' => TipoMovimiento.transferencia,
                  _ => TipoMovimiento.gasto,
                },
                categoriaId: int.tryParse(parametros['categoriaId'] ?? ''),
                categoriaNombre: parametros['categoria'],
                duplicarId: int.tryParse(parametros['duplicar'] ?? ''),
                importeInicial: int.tryParse(parametros['centimos'] ?? ''),
                importeNoValido: parametros['importeNoValido'] == '1',
                notaInicial: parametros['nota'],
                cuentaNombre: parametros['cuenta'],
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
        GoRoute(
          path: 'avisos',
          builder: (context, state) => const AvisosApplePayScreen(),
        ),
        GoRoute(
          path: 'estadisticas',
          builder: (context, state) => const EstadisticasScreen(),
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
        // /presupuestos?mes=2026-10 → los de octubre (por defecto, este mes)
        GoRoute(
          path: 'presupuestos',
          builder: (context, state) => PresupuestosScreen(
            mes: _leerMes(state.uri.queryParameters['mes']),
          ),
          routes: [
            GoRoute(
              path: 'nuevo',
              builder: (context, state) => const EditarPresupuestoScreen(),
            ),
            GoRoute(
              path: 'global',
              builder: (context, state) =>
                  const EditarPresupuestoScreen(global: true),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) => EditarPresupuestoScreen(
                presupuestoId: int.parse(state.pathParameters['id']!),
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'recurrentes',
          builder: (context, state) => const RecurrentesScreen(),
          routes: [
            GoRoute(
              path: 'nuevo',
              builder: (context, state) => const EditarRecurrenteScreen(),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) => EditarRecurrenteScreen(
                recurrenteId: int.parse(state.pathParameters['id']!),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// La ruta que se está viendo, o null al arrancar (aún no hay ninguna).
Uri? _rutaActual() {
  final actual = appRouter.routerDelegate.currentConfiguration;
  return actual.isEmpty ? null : actual.uri;
}

/// Enseña [texto] en un aviso breve en cuanto se pinte el siguiente
/// fotograma (el redirect no puede tocar la pantalla mientras navega).
void _avisoBreve(String texto) {
  WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      mensajeroApp.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(persist: false, content: Text(texto)));
    })
    ..scheduleFrame();
}

/// "2026-10" → 1 de octubre de 2026. Null si no viene o no se entiende.
DateTime? _leerMes(String? texto) {
  final partes = texto?.split('-');
  if (partes == null || partes.length != 2) return null;
  final anio = int.tryParse(partes[0]);
  final mes = int.tryParse(partes[1]);
  if (anio == null || mes == null || mes < 1 || mes > 12) return null;
  return DateTime(anio, mes);
}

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
