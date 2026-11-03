import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../../core/utils/dinero.dart';
import '../../core/utils/fechas.dart';
import '../database/app_database.dart';
import 'periodo.dart';

// Cálculos de la pantalla de estadísticas.
//
// Todo son funciones puras (sin base de datos ni widgets): reciben números
// y fechas y devuelven números y fechas. Así se pueden probar con tests
// sencillos. Los importes son céntimos (int); los porcentajes se calculan
// al final y solo se redondean al mostrarlos.

/// Gastos e ingresos de un tramo.
///
/// Con todas las cuentas, las transferencias no cuentan (se anulan). Con
/// una cuenta filtrada, lo que sale de ella por transferencias va en
/// [gastos] y lo que le llega, en [ingresos]; [transferenciasSalientes] y
/// [transferenciasEntrantes] dicen qué parte es.
class Totales {
  const Totales({
    this.gastos = 0,
    this.ingresos = 0,
    this.transferenciasSalientes = 0,
    this.transferenciasEntrantes = 0,
  }) : assert(transferenciasSalientes <= gastos),
       assert(transferenciasEntrantes <= ingresos);

  final int gastos;
  final int ingresos;
  final int transferenciasSalientes;
  final int transferenciasEntrantes;

  /// Solo lo gastado en categorías: para la media diaria y la proyección,
  /// que miden lo que gastas y no lo que mueves entre tus cuentas.
  int get gastosSinTransferencias => gastos - transferenciasSalientes;

  int get balance => ingresos - gastos;
  bool get estaVacio => gastos == 0 && ingresos == 0;

  static const cero = Totales();

  @override
  bool operator ==(Object other) =>
      other is Totales &&
      other.gastos == gastos &&
      other.ingresos == ingresos &&
      other.transferenciasSalientes == transferenciasSalientes &&
      other.transferenciasEntrantes == transferenciasEntrantes;

  @override
  int get hashCode => Object.hash(
    gastos,
    ingresos,
    transferenciasSalientes,
    transferenciasEntrantes,
  );

  @override
  String toString() =>
      'Totales(gastos: $gastos, ingresos: $ingresos, '
      'transferenciasSalientes: $transferenciasSalientes, '
      'transferenciasEntrantes: $transferenciasEntrantes)';
}

/// Lo gastado en una categoría (archivada o no) en un tramo.
class GastoCategoria {
  const GastoCategoria(this.categoria, this.centimos);

  final Categoria categoria;
  final int centimos;
}

/// Días [desde, hasta): `desde` incluido y `hasta` no (como en [Periodo]).
typedef Tramo = ({DateTime desde, DateTime hasta});

// ---------------------------------------------------------------------------
// Comparativa con el periodo anterior
// ---------------------------------------------------------------------------

/// Qué se compara con qué.
///
/// Si el periodo es el actual y no ha terminado (1-15 de noviembre), se
/// compara con el mismo tramo del anterior (1-15 de octubre): comparar
/// medio mes con un mes entero no sería justo.
class PlanComparativa {
  const PlanComparativa._({
    required this.actual,
    required this.anterior,
    required this.periodoAnterior,
    required this.enCurso,
  });

  /// Null en "Todo", que no tiene periodo anterior.
  static PlanComparativa? para(Periodo periodo, {required DateTime ahora}) {
    final inicio = periodo.inicio;
    final fin = periodo.fin;
    if (inicio == null || fin == null) return null;

    final hoy = soloDia(ahora);
    final manana = DateTime(hoy.year, hoy.month, hoy.day + 1);
    final anterior = periodo.anterior();
    final ai = anterior.inicio!;
    final af = anterior.fin!;

    // En curso: contiene a hoy y aún le quedan días después de hoy.
    final enCurso = periodo.contiene(hoy) && fin.isAfter(manana);
    if (!enCurso) {
      return PlanComparativa._(
        actual: (desde: inicio, hasta: fin),
        anterior: (desde: ai, hasta: af),
        periodoAnterior: anterior,
        enCurso: false,
      );
    }

    // Último día (incluido) del tramo equivalente en el periodo anterior.
    final DateTime ultimo = switch (periodo.tipo) {
      // El mismo día del mes; si el anterior es más corto (31 de marzo
      // frente a febrero), su último día.
      TipoPeriodo.mes => DateTime(
        ai.year,
        ai.month,
        math.min(hoy.day, diasDelMes(ai.year, ai.month)),
      ),
      // El mismo día del año anterior (el 29 de febrero pasa al 28).
      TipoPeriodo.anio => DateTime(
        ai.year,
        hoy.month,
        math.min(hoy.day, diasDelMes(ai.year, hoy.month)),
      ),
      // Semanas y rangos: los mismos días contando desde el principio.
      _ => DateTime(ai.year, ai.month, ai.day + diasEntre(inicio, hoy)),
    };
    final hasta = DateTime(ultimo.year, ultimo.month, ultimo.day + 1);

    return PlanComparativa._(
      actual: (desde: inicio, hasta: manana),
      anterior: (desde: ai, hasta: hasta.isAfter(af) ? af : hasta),
      periodoAnterior: anterior,
      enCurso: true,
    );
  }

  /// Tramo del periodo actual que se compara: entero o, si está en curso,
  /// hasta hoy incluido.
  final Tramo actual;

  /// Tramo equivalente del periodo anterior.
  final Tramo anterior;

  /// El periodo anterior entero.
  final Periodo periodoAnterior;

  /// El periodo seleccionado contiene a hoy y aún no ha terminado.
  final bool enCurso;

  /// Se compara solo un trozo del anterior (y entonces se enseña también
  /// el total del anterior completo).
  bool get recortado =>
      anterior.desde != periodoAnterior.inicio ||
      anterior.hasta != periodoAnterior.fin;

  /// Con qué se compara, para enseñarlo en mitad de una frase
  /// ("Comparado con septiembre 2026", "… con 1 – 15 oct", "… con ayer"):
  /// por eso empieza en minúscula.
  String describirAnterior({required DateTime ahora}) {
    final ultimo = DateTime(
      anterior.hasta.year,
      anterior.hasta.month,
      anterior.hasta.day - 1,
    );
    final texto = recortado
        ? Periodo.rango(anterior.desde, ultimo).titulo(ahora: ahora)
        : periodoAnterior.titulo(ahora: ahora);
    return texto.isEmpty ? texto : texto[0].toLowerCase() + texto.substring(1);
  }

  /// "Octubre completo", "2025 completo", "Semana anterior completa"…
  String get etiquetaAnteriorCompleto => switch (periodoAnterior.tipo) {
    TipoPeriodo.mes =>
      '${capitalizar(DateFormat('MMMM', 'es_ES').format(periodoAnterior.inicio!))} completo',
    TipoPeriodo.anio => '${periodoAnterior.inicio!.year} completo',
    TipoPeriodo.semana => 'Semana anterior completa',
    TipoPeriodo.dia => 'Día anterior completo',
    _ => 'Periodo anterior completo',
  };
}

/// Diferencia entre un valor y el del periodo anterior.
class Diferencia {
  const Diferencia(this.actual, this.anterior);

  final int actual;
  final int anterior;

  int get centimos => actual - anterior;

  /// En %, sobre el valor anterior. Null si el anterior es 0 (no se puede
  /// dividir entre cero): entonces solo se enseña la diferencia en euros.
  double? get porcentaje =>
      anterior == 0 ? null : centimos * 100 / anterior.abs();

  bool get sube => centimos > 0;
  bool get baja => centimos < 0;
}

/// "+19 %", "−4,5 %": con un decimal por debajo del 10 % para que los
/// cambios pequeños no se vean como "0 %".
String formatearPorcentaje(double porcentaje) {
  final signo = porcentaje > 0 ? '+' : (porcentaje < 0 ? signoMenos : '');
  final valor = porcentaje.abs();
  final texto = valor < 10
      ? valor.toStringAsFixed(1).replaceAll('.', ',').replaceAll(',0', '')
      : valor.round().toString();
  return '$signo$texto\u00A0%';
}

/// Parte de [parte] sobre [total], en % (sin redondear).
double porcentajeDe(int parte, int total) =>
    total == 0 ? 0 : parte * 100 / total;

// ---------------------------------------------------------------------------
// Media diaria y proyección
// ---------------------------------------------------------------------------

/// Entre cuántos días se reparte el gasto de [periodo]:
/// - Si está en curso, los días transcurridos hasta hoy incluido.
/// - Si ya pasó (o es futuro), todos sus días.
/// - En "Todo", desde el día del primer movimiento hasta hoy.
///
/// Se cuentan días de calendario (no bloques de 24 h), así que el cambio
/// de hora no descuadra nada.
int diasParaMedia(
  Periodo periodo, {
  required DateTime ahora,
  DateTime? primerMovimiento,
}) {
  final hoy = soloDia(ahora);
  final inicio = periodo.inicio;
  final fin = periodo.fin;
  if (inicio == null || fin == null) {
    if (primerMovimiento == null) return 0;
    return math.max(1, diasEntre(primerMovimiento, hoy) + 1);
  }
  if (periodo.contiene(hoy)) return diasEntre(inicio, hoy) + 1;
  return diasEntre(inicio, fin);
}

/// Céntimos por día, redondeando al céntimo. Null si no hay días.
int? mediaDiaria(int total, int dias) =>
    dias <= 0 ? null : _dividirRedondeando(total, dias);

/// Lo que habrás gastado a final de mes si sigues al mismo ritmo.
class Proyeccion {
  const Proyeccion({required this.total, this.limite});

  final int total;

  /// Presupuesto global del mes, si hay.
  final int? limite;

  /// Lo que te pasarías (positivo) o te sobraría (negativo).
  int? get exceso => limite == null ? null : total - limite!;
}

/// Solo para el mes actual: gasto hasta hoy × días del mes ÷ días
/// transcurridos. Se calcula de una vez (y no con la media ya redondeada)
/// para no arrastrar redondeos.
Proyeccion? proyeccionFinDeMes(
  Periodo periodo, {
  required int gastoHastaHoy,
  required DateTime ahora,
  int? limiteGlobal,
}) {
  final hoy = soloDia(ahora);
  if (periodo.tipo != TipoPeriodo.mes || !periodo.contiene(hoy)) return null;
  final dias = diasDelMes(hoy.year, hoy.month);
  return Proyeccion(
    total: _dividirRedondeando(gastoHastaHoy * dias, hoy.day),
    limite: limiteGlobal,
  );
}

/// a ÷ b redondeando al entero más cercano (b > 0).
int _dividirRedondeando(int a, int b) =>
    a >= 0 ? (a + b ~/ 2) ~/ b : -((-a + b ~/ 2) ~/ b);

// ---------------------------------------------------------------------------
// Evolución mensual
// ---------------------------------------------------------------------------

/// Gastos e ingresos de un mes.
class TotalesMes {
  const TotalesMes(this.mes, this.totales);

  /// Día 1 del mes.
  final DateTime mes;
  final Totales totales;
}

/// Mes en el que termina el gráfico de evolución: el del último día del
/// periodo, pero sin pasar del mes actual si el periodo está en curso (el
/// año 2026 visto en noviembre acaba en noviembre). En "Todo", el actual.
DateTime mesFinalEvolucion(Periodo periodo, {required DateTime ahora}) {
  final hoy = soloDia(ahora);
  final fin = periodo.fin;
  if (fin == null || periodo.contiene(hoy)) {
    return DateTime(hoy.year, hoy.month);
  }
  final ultimo = DateTime(fin.year, fin.month, fin.day - 1);
  return DateTime(ultimo.year, ultimo.month);
}

/// Los [n] meses que acaban en [mesFinal], del más antiguo al más
/// reciente, con 0 en los que no hay datos.
List<TotalesMes> serieMensual(
  Map<DateTime, Totales> porMes,
  DateTime mesFinal, {
  int n = 12,
}) {
  final serie = <TotalesMes>[];
  for (var i = n - 1; i >= 0; i--) {
    final mes = DateTime(mesFinal.year, mesFinal.month - i);
    serie.add(TotalesMes(mes, porMes[mes] ?? Totales.cero));
  }
  return serie;
}

/// Media de gastos por mes de la serie, contando solo los meses desde el
/// del primer movimiento (los de antes de usar la app hundirían la media)
/// y hasta el actual (los futuros aún no han pasado). Null si no queda
/// ninguno.
int? mediaMensualGastos(
  List<TotalesMes> serie, {
  required DateTime? primerMovimiento,
  required DateTime ahora,
}) {
  if (primerMovimiento == null) return null;
  final desde = DateTime(primerMovimiento.year, primerMovimiento.month);
  final hasta = DateTime(ahora.year, ahora.month);
  final meses = serie.where(
    (m) => !m.mes.isBefore(desde) && !m.mes.isAfter(hasta),
  );
  if (meses.isEmpty) return null;
  final total = meses.fold(0, (suma, m) => suma + m.totales.gastos);
  return _dividirRedondeando(total, meses.length);
}

/// Escala "bonita" para el eje vertical: el máximo y la distancia entre
/// líneas son 1, 2, 2,5 o 5 por una potencia de 10 (50 €, 250 €, 1.000 €…).
({int maximo, int intervalo}) escalaEje(int valorMaximo, {int lineas = 4}) {
  if (valorMaximo <= 0) return (maximo: 10000, intervalo: 2500);
  final bruto = valorMaximo / lineas;
  var potencia = 1;
  while (potencia * 10 <= bruto) {
    potencia *= 10;
  }
  final intervalo = [
    1,
    2,
    2.5,
    5,
    10,
  ].map((f) => (f * potencia).round()).firstWhere((paso) => paso >= bruto);
  final pasos = (valorMaximo / intervalo).ceil();
  return (maximo: pasos * intervalo, intervalo: intervalo);
}

/// Etiqueta corta para el eje: "850 €", "1,2 mil €", "12 mil €".
String formatearEje(int centimos) {
  final euros = centimos ~/ 100;
  if (euros.abs() < 1000) return '$euros\u00A0€';
  final miles = euros / 1000;
  final texto = miles == miles.roundToDouble()
      ? miles.round().toString()
      : miles.toStringAsFixed(1).replaceAll('.', ',');
  return '$texto\u00A0mil\u00A0€';
}
