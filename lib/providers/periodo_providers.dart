import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/movimiento_detalle.dart';
import '../data/models/periodo.dart';
import '../data/models/resumen_periodo.dart';
import 'datos_providers.dart';

/// Periodo que se está viendo. Empieza en el mes actual.
///
/// Un Notifier guarda un estado ([state]) y expone métodos para cambiarlo.
/// Cada vez que se asigna un `state` nuevo, todo lo que lo escucha se
/// actualiza.
class PeriodoNotifier extends Notifier<Periodo> {
  @override
  Periodo build() => Periodo.de(TipoPeriodo.mes);

  void anterior() => state = state.anterior();
  void siguiente() => state = state.siguiente();
  void cambiar(Periodo periodo) => state = periodo;
  void cambiarTipo(TipoPeriodo tipo) => state = state.cambiarTipo(tipo);

  /// Vuelve al periodo (del mismo tipo) que contiene a hoy.
  void irAHoy() => state = state.conFecha(DateTime.now());
}

final periodoProvider = NotifierProvider<PeriodoNotifier, Periodo>(
  PeriodoNotifier.new,
);

/// Cuenta por la que se filtra la pantalla principal (null = todas).
class CuentaFiltroNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void seleccionar(int? cuentaId) => state = cuentaId;
}

final cuentaFiltroProvider = NotifierProvider<CuentaFiltroNotifier, int?>(
  CuentaFiltroNotifier.new,
);

/// Movimientos del periodo y cuenta seleccionados. Se vuelve a suscribir
/// solo cuando cambia el periodo o la cuenta.
final movimientosPeriodoProvider = StreamProvider<List<MovimientoDetalle>>((
  ref,
) {
  final periodo = ref.watch(periodoProvider);
  final cuentaId = ref.watch(cuentaFiltroProvider);
  return ref
      .watch(movimientosRepositoryProvider)
      .observarEnRango(
        desde: periodo.inicio,
        hasta: periodo.fin,
        cuentaId: cuentaId,
      );
});

/// Totales del periodo, o null mientras carga por primera vez.
///
/// Al cambiar de periodo, `.value` sigue devolviendo los datos anteriores
/// hasta que llegan los nuevos, así la pantalla no parpadea.
final resumenPeriodoProvider = Provider<ResumenPeriodo?>((ref) {
  final movimientos = ref.watch(movimientosPeriodoProvider).value;
  if (movimientos == null) return null;
  return ResumenPeriodo.calcular(
    movimientos,
    cuentaId: ref.watch(cuentaFiltroProvider),
  );
});
