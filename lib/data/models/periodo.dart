import 'package:intl/intl.dart';

import '../../core/utils/fechas.dart';

enum TipoPeriodo { dia, semana, mes, anio, todo, personalizado }

/// Intervalo de tiempo que se está viendo en la pantalla principal.
///
/// Es inmutable: para "ir al mes anterior" se crea un Periodo nuevo. Así
/// Riverpod detecta el cambio y repinta lo que dependa de él.
class Periodo {
  const Periodo._(this.tipo, this.inicio, this.fin);

  /// El periodo de [tipo] que contiene a [fecha] (por defecto, hoy).
  factory Periodo.de(TipoPeriodo tipo, [DateTime? fecha]) {
    final f = fecha ?? DateTime.now();
    return switch (tipo) {
      TipoPeriodo.dia => Periodo._(
        tipo,
        DateTime(f.year, f.month, f.day),
        DateTime(f.year, f.month, f.day + 1),
      ),
      // La semana empieza en lunes. weekday: lunes = 1 … domingo = 7.
      TipoPeriodo.semana => Periodo._(
        tipo,
        DateTime(f.year, f.month, f.day - (f.weekday - 1)),
        DateTime(f.year, f.month, f.day - (f.weekday - 1) + 7),
      ),
      TipoPeriodo.mes => Periodo._(
        tipo,
        DateTime(f.year, f.month),
        DateTime(f.year, f.month + 1),
      ),
      TipoPeriodo.anio => Periodo._(
        tipo,
        DateTime(f.year),
        DateTime(f.year + 1),
      ),
      TipoPeriodo.todo => const Periodo._(TipoPeriodo.todo, null, null),
      // Sin fechas concretas, un rango personalizado empieza siendo hoy.
      TipoPeriodo.personalizado => Periodo.rango(f, f),
    };
  }

  /// Rango personalizado, con ambos días incluidos.
  factory Periodo.rango(DateTime desde, DateTime hasta) => Periodo._(
    TipoPeriodo.personalizado,
    soloDia(desde),
    DateTime(hasta.year, hasta.month, hasta.day + 1),
  );

  final TipoPeriodo tipo;

  /// Primer instante incluido. Nulo en "todo".
  final DateTime? inicio;

  /// Primer instante que YA NO está incluido. Nulo en "todo".
  final DateTime? fin;

  bool get esNavegable => tipo != TipoPeriodo.todo;

  bool contiene(DateTime fecha) =>
      (inicio == null || !fecha.isBefore(inicio!)) &&
      (fin == null || fecha.isBefore(fin!));

  /// El mismo tipo de periodo, pero el que contiene a [fecha]. Un rango
  /// personalizado conserva su duración y termina en [fecha].
  Periodo conFecha(DateTime fecha) {
    if (tipo != TipoPeriodo.personalizado) return Periodo.de(tipo, fecha);
    final dias = diasEntre(inicio!, fin!);
    return Periodo.rango(
      DateTime(fecha.year, fecha.month, fecha.day - dias + 1),
      fecha,
    );
  }

  /// Otro tipo de periodo "en el mismo sitio".
  ///
  /// - Si se está viendo el presente: el que contiene a hoy.
  /// - A uno más pequeño (de mes a semana): el que contiene el primer día.
  /// - A uno más grande (de semana a mes): el que contiene la mitad del
  ///   periodo actual. Así una semana a caballo entre agosto y septiembre
  ///   va al mes en el que tiene más días.
  Periodo cambiarTipo(TipoPeriodo nuevo, {DateTime? ahora}) {
    final hoy = ahora ?? DateTime.now();
    final i = inicio;
    final DateTime referencia;
    if (i == null || contiene(hoy)) {
      referencia = hoy;
    } else if (tipo != TipoPeriodo.personalizado && nuevo.index < tipo.index) {
      referencia = i;
    } else {
      referencia = DateTime(i.year, i.month, i.day + diasEntre(i, fin!) ~/ 2);
    }
    return Periodo.de(nuevo, referencia);
  }

  Periodo anterior() => _desplazar(-1);
  Periodo siguiente() => _desplazar(1);

  Periodo _desplazar(int pasos) {
    final i = inicio;
    if (i == null) return this;
    return switch (tipo) {
      TipoPeriodo.dia => Periodo.de(
        tipo,
        DateTime(i.year, i.month, i.day + pasos),
      ),
      TipoPeriodo.semana => Periodo.de(
        tipo,
        DateTime(i.year, i.month, i.day + 7 * pasos),
      ),
      TipoPeriodo.mes => Periodo.de(tipo, DateTime(i.year, i.month + pasos)),
      TipoPeriodo.anio => Periodo.de(tipo, DateTime(i.year + pasos)),
      TipoPeriodo.todo => this,
      // Un rango se desplaza tantos días como dure.
      TipoPeriodo.personalizado => () {
        final dias = diasEntre(i, fin!) * pasos;
        return Periodo.rango(
          DateTime(i.year, i.month, i.day + dias),
          DateTime(fin!.year, fin!.month, fin!.day - 1 + dias),
        );
      }(),
    };
  }

  /// Título para la cabecera: "Octubre 2026", "20 – 26 oct", "Hoy"…
  String titulo({DateTime? ahora}) {
    final hoy = ahora ?? DateTime.now();
    final i = inicio;
    if (i == null) return 'Todo';
    final ultimoDia = DateTime(fin!.year, fin!.month, fin!.day - 1);
    return switch (tipo) {
      TipoPeriodo.dia => etiquetaDiaLarga(i, ahora: hoy),
      TipoPeriodo.mes => capitalizar(DateFormat('MMMM y', 'es_ES').format(i)),
      TipoPeriodo.anio => '${i.year}',
      TipoPeriodo.semana ||
      TipoPeriodo.personalizado => _textoRango(i, ultimoDia, hoy),
      TipoPeriodo.todo => 'Todo',
    };
  }

  static String _textoRango(DateTime desde, DateTime hasta, DateTime hoy) {
    if (mismoDia(desde, hasta)) return etiquetaDiaLarga(desde, ahora: hoy);
    final conAnio = hasta.year != hoy.year || desde.year != hasta.year;
    final finTexto = DateFormat(
      conAnio ? 'd MMM y' : 'd MMM',
      'es_ES',
    ).format(hasta);
    if (desde.year == hasta.year && desde.month == hasta.month) {
      return '${desde.day} – $finTexto';
    }
    final patronInicio = desde.year == hasta.year ? 'd MMM' : 'd MMM y';
    return '${DateFormat(patronInicio, 'es_ES').format(desde)} – $finTexto';
  }

  @override
  bool operator ==(Object other) =>
      other is Periodo &&
      other.tipo == tipo &&
      other.inicio == inicio &&
      other.fin == fin;

  @override
  int get hashCode => Object.hash(tipo, inicio, fin);
}
