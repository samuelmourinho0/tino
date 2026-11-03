import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../../core/utils/fechas.dart';
import '../database/app_database.dart';

/// Cada cuánto se repite un movimiento recurrente: cada [intervalo] días,
/// semanas, meses o años.
///
/// Solo trabaja con días (sin hora), así que el cambio de hora no le afecta.
class Repeticion {
  const Repeticion(this.frecuencia, [this.intervalo = 1]);

  final Frecuencia frecuencia;
  final int intervalo;

  /// La repetición que sigue a [fecha].
  ///
  /// [inicio] es la primera fecha de la serie. En los meses y los años su
  /// día es el que manda: una serie que empieza el 31 de enero se apunta
  /// el 28 (o 29) de febrero y vuelve al 31 en marzo, en vez de quedarse
  /// para siempre en el 28.
  DateTime siguiente(DateTime fecha, {required DateTime inicio}) =>
      switch (frecuencia) {
        Frecuencia.diaria => DateTime(
          fecha.year,
          fecha.month,
          fecha.day + intervalo,
        ),
        Frecuencia.semanal => DateTime(
          fecha.year,
          fecha.month,
          fecha.day + 7 * intervalo,
        ),
        Frecuencia.mensual => _diaDelMes(
          fecha.year,
          fecha.month + intervalo,
          inicio.day,
        ),
        Frecuencia.anual => _diaDelMes(
          fecha.year + intervalo,
          inicio.month,
          inicio.day,
        ),
      };

  /// El [dia] del mes indicado o, si ese mes es más corto, su último día.
  /// [mes] puede pasarse de 12 (DateTime lo convierte al año siguiente).
  static DateTime _diaDelMes(int anio, int mes, int dia) {
    final primero = DateTime(anio, mes);
    final ultimo = diasDelMes(primero.year, primero.month);
    return DateTime(primero.year, primero.month, math.min(dia, ultimo));
  }

  /// "Cada mes", "Cada 2 semanas"…
  String get texto => intervalo == 1
      ? 'Cada ${switch (frecuencia) {
          Frecuencia.diaria => 'día',
          Frecuencia.semanal => 'semana',
          Frecuencia.mensual => 'mes',
          Frecuencia.anual => 'año',
        }}'
      : 'Cada $intervalo $unidad';

  /// Unidad para el selector "Cada [2] semanas": en singular o plural.
  String get unidad => switch (frecuencia) {
    Frecuencia.diaria => intervalo == 1 ? 'día' : 'días',
    Frecuencia.semanal => intervalo == 1 ? 'semana' : 'semanas',
    Frecuencia.mensual => intervalo == 1 ? 'mes' : 'meses',
    Frecuencia.anual => intervalo == 1 ? 'año' : 'años',
  };

  /// Frase completa a partir del día de inicio: "Cada mes, el día 1",
  /// "Cada semana, los lunes", "Cada año, el 5 de marzo".
  String describir(DateTime inicio) => switch (frecuencia) {
    Frecuencia.diaria => texto,
    Frecuencia.semanal =>
      '$texto, los ${DateFormat('EEEE', 'es_ES').format(inicio)}',
    Frecuencia.mensual =>
      inicio.day > 28
          ? '$texto, el día ${inicio.day} (o el último del mes)'
          : '$texto, el día ${inicio.day}',
    Frecuencia.anual =>
      "$texto, el ${DateFormat("d 'de' MMMM", 'es_ES').format(inicio)}",
  };

  /// Lo que supone [importe] al mes, aproximado (un mes ≈ 30,44 días).
  /// Sirve para el resumen de la lista de recurrentes.
  int alMes(int importe) {
    final porMes = switch (frecuencia) {
      Frecuencia.diaria => importe * 365.25 / 12,
      Frecuencia.semanal => importe * 365.25 / 7 / 12,
      Frecuencia.mensual => importe.toDouble(),
      Frecuencia.anual => importe / 12,
    };
    return (porMes / intervalo).round();
  }

  @override
  bool operator ==(Object other) =>
      other is Repeticion &&
      other.frecuencia == frecuencia &&
      other.intervalo == intervalo;

  @override
  int get hashCode => Object.hash(frecuencia, intervalo);
}

/// Atajos de lectura sobre la fila de la base de datos.
extension RepeticionDeRecurrente on Recurrente {
  Repeticion get repeticion => Repeticion(frecuencia, intervalo);

  /// Ya no le quedan repeticiones (la siguiente cae después del final).
  bool get terminado => fechaFin != null && proximaFecha.isAfter(fechaFin!);
}
