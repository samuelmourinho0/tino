import '../../core/utils/fechas.dart';
import '../database/app_database.dart';
import 'estadisticas.dart';
import 'periodo.dart';

// Lo que enseña cada bloque de la pantalla de estadísticas, ya calculado
// a partir de los datos de la base de datos. Son funciones puras: los
// providers les pasan los números y ellas no saben de dónde vienen.

// ---------------------------------------------------------------------------
// 1. Resumen
// ---------------------------------------------------------------------------

/// Una fila del desglose por categoría.
class FilaCategoria {
  const FilaCategoria({
    required this.categoria,
    required this.centimos,
    required this.porcentaje,
    this.diferencia,
  });

  /// Null en la fila de las transferencias que salen de la cuenta filtrada.
  final Categoria? categoria;

  /// Gastado en el periodo.
  final int centimos;

  bool get esTransferencias => categoria == null;

  /// Parte del gasto total del periodo (0-100).
  final double porcentaje;

  /// Frente al periodo anterior (null en "Todo").
  final Diferencia? diferencia;
}

class ResumenEstadisticas {
  const ResumenEstadisticas({
    required this.totales,
    required this.plan,
    required this.actualComparable,
    required this.anterior,
    required this.anteriorCompleto,
    required this.categorias,
  });

  /// [gastoCategorias] es lo del periodo entero; [gastoCategoriasComparable]
  /// y [gastoCategoriasAnterior], los tramos que se comparan.
  factory ResumenEstadisticas.calcular({
    required Totales totales,
    required PlanComparativa? plan,
    required Totales? actualComparable,
    required Totales? anterior,
    required Totales? anteriorCompleto,
    required List<GastoCategoria> gastoCategorias,
    required List<GastoCategoria>? gastoCategoriasComparable,
    required List<GastoCategoria>? gastoCategoriasAnterior,
  }) {
    Map<int, GastoCategoria> porId(List<GastoCategoria>? lista) => {
      for (final g in lista ?? const <GastoCategoria>[]) g.categoria.id: g,
    };
    final actuales = porId(gastoCategorias);
    final comparables = porId(gastoCategoriasComparable);
    final anteriores = porId(gastoCategoriasAnterior);
    final hayComparativa = plan != null;

    // Las del periodo y, con 0, las que solo tuvieron gasto en el
    // anterior (también es útil ver que este mes no has gastado en ocio).
    final ids = {...actuales.keys, if (hayComparativa) ...anteriores.keys};
    final filas = [
      for (final id in ids)
        FilaCategoria(
          categoria: (actuales[id] ?? anteriores[id])!.categoria,
          centimos: actuales[id]?.centimos ?? 0,
          porcentaje: porcentajeDe(actuales[id]?.centimos ?? 0, totales.gastos),
          diferencia: hayComparativa
              ? Diferencia(
                  comparables[id]?.centimos ?? 0,
                  anteriores[id]?.centimos ?? 0,
                )
              : null,
        ),
    ];
    // De mayor a menor; a igualdad, la que más gastó antes.
    filas.sort((a, b) {
      final porImporte = b.centimos.compareTo(a.centimos);
      if (porImporte != 0) return porImporte;
      return (b.diferencia?.anterior ?? 0).compareTo(
        a.diferencia?.anterior ?? 0,
      );
    });

    // Con una cuenta filtrada, lo que salió de ella por transferencias es
    // parte de los gastos: va en su propia fila, al final, para no
    // mezclarse con las categorías. Como ellas, sale también con 0 si en
    // el periodo anterior sí hubo.
    final salientes = totales.transferenciasSalientes;
    final salientesAntes = anterior?.transferenciasSalientes ?? 0;
    if (salientes > 0 || (hayComparativa && salientesAntes > 0)) {
      filas.add(
        FilaCategoria(
          categoria: null,
          centimos: salientes,
          porcentaje: porcentajeDe(salientes, totales.gastos),
          diferencia: hayComparativa
              ? Diferencia(
                  actualComparable?.transferenciasSalientes ?? 0,
                  salientesAntes,
                )
              : null,
        ),
      );
    }

    return ResumenEstadisticas(
      totales: totales,
      plan: plan,
      actualComparable: actualComparable,
      anterior: anterior,
      anteriorCompleto: anteriorCompleto,
      categorias: filas,
    );
  }

  /// Del periodo entero (como en la pantalla principal).
  final Totales totales;

  /// Null en "Todo".
  final PlanComparativa? plan;

  /// Tramos que se comparan (null en "Todo").
  final Totales? actualComparable;
  final Totales? anterior;

  /// El periodo anterior entero (igual que [anterior] si no se recorta).
  final Totales? anteriorCompleto;

  final List<FilaCategoria> categorias;

  bool get estaVacio => totales.estaVacio && categorias.isEmpty;

  Diferencia? _dif(int Function(Totales t) campo) =>
      actualComparable == null || anterior == null
      ? null
      : Diferencia(campo(actualComparable!), campo(anterior!));

  Diferencia? get difGastos => _dif((t) => t.gastos);
  Diferencia? get difIngresos => _dif((t) => t.ingresos);
  Diferencia? get difBalance => _dif((t) => t.balance);
}

// ---------------------------------------------------------------------------
// 2. Evolución mensual
// ---------------------------------------------------------------------------

class EvolucionMensual {
  const EvolucionMensual({
    required this.serie,
    required this.media,
    required this.presupuestoGlobal,
    required this.mesSeleccionado,
  });

  /// 12 meses, del más antiguo al más reciente.
  final List<TotalesMes> serie;

  /// Media mensual de gastos (desde el primer movimiento). Null si no hay.
  final int? media;

  /// Límite global del mes (fase 4), si hay y no se filtra por cuenta.
  final int? presupuestoGlobal;

  /// Mes que se está viendo, para resaltarlo (null si el periodo no es un
  /// mes).
  final DateTime? mesSeleccionado;

  bool get estaVacia => serie.every((m) => m.totales.estaVacio);

  /// El valor más alto que hay que dibujar (barras y líneas).
  int get maximo => [
    for (final m in serie) ...[m.totales.gastos, m.totales.ingresos],
    media ?? 0,
    presupuestoGlobal ?? 0,
  ].fold(0, (a, b) => a > b ? a : b);
}

// ---------------------------------------------------------------------------
// 3. Media diaria
// ---------------------------------------------------------------------------

class MediaDiariaEstadisticas {
  const MediaDiariaEstadisticas({
    required this.media,
    required this.dias,
    required this.mediaAnterior,
    required this.proyeccion,
    required this.gastoPorDia,
    required this.diasDelPeriodo,
    required this.hoy,
  });

  factory MediaDiariaEstadisticas.calcular({
    required Periodo periodo,
    required DateTime ahora,
    required PlanComparativa? plan,
    required int gastoComparable,
    required int? gastoAnteriorCompleto,
    required DateTime? primerMovimiento,
    required int? limiteGlobal,
    required Map<DateTime, int>? gastoPorDia,
  }) {
    final dias = diasParaMedia(
      periodo,
      ahora: ahora,
      primerMovimiento: primerMovimiento,
    );
    final anterior = plan?.periodoAnterior;
    // El anterior ya terminó: su gasto entero entre todos sus días.
    final mediaAnterior = anterior == null || gastoAnteriorCompleto == null
        ? null
        : mediaDiaria(
            gastoAnteriorCompleto,
            diasEntre(anterior.inicio!, anterior.fin!),
          );

    // El gráfico de cada día, solo en semanas y meses.
    final inicio = periodo.inicio;
    final conGrafico =
        gastoPorDia != null &&
        inicio != null &&
        (periodo.tipo == TipoPeriodo.semana || periodo.tipo == TipoPeriodo.mes);

    return MediaDiariaEstadisticas(
      media: mediaDiaria(gastoComparable, dias),
      dias: dias,
      mediaAnterior: mediaAnterior,
      proyeccion: proyeccionFinDeMes(
        periodo,
        gastoHastaHoy: gastoComparable,
        ahora: ahora,
        limiteGlobal: limiteGlobal,
      ),
      gastoPorDia: conGrafico ? gastoPorDia : null,
      diasDelPeriodo: conGrafico
          ? [
              for (var i = 0; i < diasEntre(inicio, periodo.fin!); i++)
                DateTime(inicio.year, inicio.month, inicio.day + i),
            ]
          : const [],
      hoy: soloDia(ahora),
    );
  }

  /// Céntimos al día (null si no hay días que contar).
  final int? media;

  /// Entre cuántos días se ha repartido.
  final int dias;

  final int? mediaAnterior;
  final Proyeccion? proyeccion;

  /// Gasto de cada día (solo en semanas y meses).
  final Map<DateTime, int>? gastoPorDia;
  final List<DateTime> diasDelPeriodo;
  final DateTime hoy;

  Diferencia? get diferencia => media == null || mediaAnterior == null
      ? null
      : Diferencia(media!, mediaAnterior!);
}
