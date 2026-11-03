import 'package:intl/intl.dart';

/// Utilidades de fechas en español.
///
/// Nota: para sumar días usamos `DateTime(año, mes, día + n)` y no
/// `fecha.add(Duration(days: n))`. Con el cambio de hora (marzo y octubre)
/// un día no siempre dura 24 h, y el constructor lo tiene en cuenta.

/// Quita la hora: 27/10/2026 18:42 → 27/10/2026 00:00.
DateTime soloDia(DateTime fecha) =>
    DateTime(fecha.year, fecha.month, fecha.day);

/// Días que tiene un mes. El "día 0" del mes siguiente es el último de
/// este, y DateTime ya sabe qué años son bisiestos.
int diasDelMes(int anio, int mes) => DateTime(anio, mes + 1, 0).day;

bool mismoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Días naturales entre dos fechas (ignorando la hora). Se calcula en UTC
/// para que el cambio de hora no reste un día.
int diasEntre(DateTime desde, DateTime hasta) => DateTime.utc(
  hasta.year,
  hasta.month,
  hasta.day,
).difference(DateTime.utc(desde.year, desde.month, desde.day)).inDays;

String capitalizar(String texto) =>
    texto.isEmpty ? texto : texto[0].toUpperCase() + texto.substring(1);

/// "Hoy", "Ayer", "Mañana" o "Lunes, 20 de octubre" (con el año si no es
/// el actual).
String etiquetaDiaLarga(DateTime fecha, {DateTime? ahora}) {
  final hoy = ahora ?? DateTime.now();
  final relativa = _etiquetaRelativa(fecha, hoy);
  if (relativa != null) return relativa;
  final patron = fecha.year == hoy.year
      ? "EEEE, d 'de' MMMM"
      : "EEEE, d 'de' MMMM 'de' y";
  return capitalizar(DateFormat(patron, 'es_ES').format(fecha));
}

/// "Hoy", "Ayer", "Mañana" o "20 oct" (con el año si no es el actual).
String etiquetaDiaCorta(DateTime fecha, {DateTime? ahora}) {
  final hoy = ahora ?? DateTime.now();
  final relativa = _etiquetaRelativa(fecha, hoy);
  if (relativa != null) return relativa;
  final patron = fecha.year == hoy.year ? 'd MMM' : 'd MMM y';
  return DateFormat(patron, 'es_ES').format(fecha);
}

String? _etiquetaRelativa(DateTime fecha, DateTime hoy) =>
    switch (diasEntre(hoy, fecha)) {
      0 => 'Hoy',
      -1 => 'Ayer',
      1 => 'Mañana',
      _ => null,
    };
