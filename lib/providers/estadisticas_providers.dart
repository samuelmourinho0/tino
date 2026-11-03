import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/estadisticas.dart';
import '../data/models/periodo.dart';
import '../data/models/vista_estadisticas.dart';
import '../data/repositories/estadisticas_repository.dart';
import 'datos_providers.dart';
import 'periodo_providers.dart';
import 'presupuestos_providers.dart';

// Providers de la pantalla de estadísticas.
//
// Usan el MISMO periodo y la MISMA cuenta que la pantalla principal
// (periodoProvider y cuentaFiltroProvider): si cambias de mes aquí, al
// volver la principal también está en ese mes.

final estadisticasRepositoryProvider = Provider(
  (ref) => EstadisticasRepository(ref.watch(baseDatosProvider)),
);

/// Un tramo de fechas y una cuenta (null = sin límite / todas). Es un
/// record, así que dos iguales son la misma clave del "family".
typedef FiltroTramo = ({DateTime? desde, DateTime? hasta, int? cuentaId});

final totalesProvider = StreamProvider.autoDispose.family<Totales, FiltroTramo>(
  (ref, f) => ref
      .watch(estadisticasRepositoryProvider)
      .observarTotales(desde: f.desde, hasta: f.hasta, cuentaId: f.cuentaId),
);

final gastoCategoriasProvider = StreamProvider.autoDispose
    .family<List<GastoCategoria>, FiltroTramo>(
      (ref, f) => ref
          .watch(estadisticasRepositoryProvider)
          .observarGastoPorCategoria(
            desde: f.desde,
            hasta: f.hasta,
            cuentaId: f.cuentaId,
          ),
    );

final totalesPorMesProvider = StreamProvider.autoDispose
    .family<Map<DateTime, Totales>, FiltroTramo>(
      (ref, f) => ref
          .watch(estadisticasRepositoryProvider)
          .observarPorMes(
            desde: f.desde!,
            hasta: f.hasta!,
            cuentaId: f.cuentaId,
          ),
    );

final gastoPorDiaProvider = StreamProvider.autoDispose
    .family<Map<DateTime, int>, FiltroTramo>(
      (ref, f) => ref
          .watch(estadisticasRepositoryProvider)
          .observarGastoPorDia(
            desde: f.desde!,
            hasta: f.hasta!,
            cuentaId: f.cuentaId,
          ),
    );

/// Fecha del primer movimiento (de una cuenta o de todas).
final primerMovimientoProvider = StreamProvider.autoDispose
    .family<DateTime?, int?>(
      (ref, cuentaId) => ref
          .watch(estadisticasRepositoryProvider)
          .observarPrimerMovimiento(cuentaId: cuentaId),
    );

/// Límite global del mes, solo si no se filtra por cuenta: el presupuesto
/// cuenta los gastos de todas las cuentas y no se puede comparar con los de
/// una sola.
final _limiteGlobalProvider = Provider.autoDispose<AsyncValue<int?>>((ref) {
  if (ref.watch(cuentaFiltroProvider) != null) return const AsyncData(null);
  return ref.watch(presupuestoGlobalProvider);
});

/// El valor si ya ha llegado, o lanza [_Cargando] para que el provider
/// que lo pide devuelva null mientras tanto.
T _valor<T>(AsyncValue<T> async) =>
    async.hasValue ? async.requireValue : throw const _Cargando();

class _Cargando implements Exception {
  const _Cargando();
}

/// Ejecuta [calcular] y devuelve null si algún dato aún no ha llegado.
///
/// Importante: antes hay que hacer TODOS los ref.watch (fuera de aquí).
/// Así las consultas se lanzan a la vez y no una detrás de otra.
T? _cuandoCargue<T>(T Function() calcular) {
  try {
    return calcular();
  } on _Cargando {
    return null;
  }
}

/// Bloque 1: totales, comparativa y desglose por categoría.
final resumenEstadisticasProvider = Provider.autoDispose<ResumenEstadisticas?>((
  ref,
) {
  final periodo = ref.watch(periodoProvider);
  final cuentaId = ref.watch(cuentaFiltroProvider);
  final plan = PlanComparativa.para(periodo, ahora: DateTime.now());
  FiltroTramo f(DateTime? desde, DateTime? hasta) =>
      (desde: desde, hasta: hasta, cuentaId: cuentaId);
  final delPeriodo = f(periodo.inicio, periodo.fin);

  final totales = ref.watch(totalesProvider(delPeriodo));
  final categorias = ref.watch(gastoCategoriasProvider(delPeriodo));
  // Si el periodo no está en curso, el tramo comparable es el periodo
  // entero y no hace falta otra consulta.
  final comparable = plan == null || !plan.enCurso
      ? null
      : f(plan.actual.desde, plan.actual.hasta);
  final anterior = plan == null
      ? null
      : f(plan.anterior.desde, plan.anterior.hasta);
  final completo = plan == null
      ? null
      : f(plan.periodoAnterior.inicio, plan.periodoAnterior.fin);

  final totalesComparable = comparable == null
      ? totales
      : ref.watch(totalesProvider(comparable));
  final categoriasComparable = comparable == null
      ? categorias
      : ref.watch(gastoCategoriasProvider(comparable));
  final totalesAnterior = anterior == null
      ? null
      : ref.watch(totalesProvider(anterior));
  final categoriasAnterior = anterior == null
      ? null
      : ref.watch(gastoCategoriasProvider(anterior));
  final totalesCompleto = completo == null
      ? null
      : ref.watch(totalesProvider(completo));

  return _cuandoCargue(
    () => ResumenEstadisticas.calcular(
      totales: _valor(totales),
      plan: plan,
      actualComparable: plan == null ? null : _valor(totalesComparable),
      anterior: totalesAnterior == null ? null : _valor(totalesAnterior),
      anteriorCompleto: totalesCompleto == null
          ? null
          : _valor(totalesCompleto),
      gastoCategorias: _valor(categorias),
      gastoCategoriasComparable: plan == null
          ? null
          : _valor(categoriasComparable),
      gastoCategoriasAnterior: categoriasAnterior == null
          ? null
          : _valor(categoriasAnterior),
    ),
  );
});

/// Bloque 2: los 12 meses que acaban en el del periodo.
final evolucionMensualProvider = Provider.autoDispose<EvolucionMensual?>((ref) {
  final periodo = ref.watch(periodoProvider);
  final cuentaId = ref.watch(cuentaFiltroProvider);
  final ahora = DateTime.now();
  final mesFinal = mesFinalEvolucion(periodo, ahora: ahora);
  final porMes = ref.watch(
    totalesPorMesProvider((
      desde: DateTime(mesFinal.year, mesFinal.month - 11),
      hasta: DateTime(mesFinal.year, mesFinal.month + 1),
      cuentaId: cuentaId,
    )),
  );
  final primero = ref.watch(primerMovimientoProvider(cuentaId));
  final limite = ref.watch(_limiteGlobalProvider);

  return _cuandoCargue(() {
    final serie = serieMensual(_valor(porMes), mesFinal);
    return EvolucionMensual(
      serie: serie,
      media: mediaMensualGastos(
        serie,
        primerMovimiento: _valor(primero),
        ahora: ahora,
      ),
      presupuestoGlobal: _valor(limite),
      mesSeleccionado: periodo.tipo == TipoPeriodo.mes ? periodo.inicio : null,
    );
  });
});

/// Bloque 3: media diaria, la del periodo anterior y la proyección.
final mediaDiariaProvider = Provider.autoDispose<MediaDiariaEstadisticas?>((
  ref,
) {
  final periodo = ref.watch(periodoProvider);
  final cuentaId = ref.watch(cuentaFiltroProvider);
  final ahora = DateTime.now();
  final plan = PlanComparativa.para(periodo, ahora: ahora);
  FiltroTramo f(DateTime? desde, DateTime? hasta) =>
      (desde: desde, hasta: hasta, cuentaId: cuentaId);

  // En curso: lo gastado hasta hoy (se divide entre los días que han
  // pasado). Si no, el periodo entero.
  final comparable = ref.watch(
    totalesProvider(
      plan == null
          ? f(periodo.inicio, periodo.fin)
          : f(plan.actual.desde, plan.actual.hasta),
    ),
  );
  final anteriorCompleto = plan == null
      ? null
      : ref.watch(
          totalesProvider(
            f(plan.periodoAnterior.inicio, plan.periodoAnterior.fin),
          ),
        );
  final primero = ref.watch(primerMovimientoProvider(cuentaId));
  final limite = ref.watch(_limiteGlobalProvider);
  final conGrafico =
      periodo.tipo == TipoPeriodo.semana || periodo.tipo == TipoPeriodo.mes;
  final porDia = conGrafico
      ? ref.watch(gastoPorDiaProvider(f(periodo.inicio, periodo.fin)))
      : null;

  // La media y la proyección miden lo que gastas, no lo que mueves entre
  // tus cuentas: sin transferencias aunque se filtre por una cuenta.
  return _cuandoCargue(
    () => MediaDiariaEstadisticas.calcular(
      periodo: periodo,
      ahora: ahora,
      plan: plan,
      gastoComparable: _valor(comparable).gastosSinTransferencias,
      gastoAnteriorCompleto: anteriorCompleto == null
          ? null
          : _valor(anteriorCompleto).gastosSinTransferencias,
      primerMovimiento: _valor(primero),
      limiteGlobal: _valor(limite),
      gastoPorDia: porDia == null ? null : _valor(porDia),
    ),
  );
});
