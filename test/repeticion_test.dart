import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/repeticion.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  /// Las [n] primeras fechas de una serie que empieza en [inicio].
  List<String> serie(Repeticion r, DateTime inicio, int n) {
    final fechas = [inicio];
    while (fechas.length < n) {
      fechas.add(r.siguiente(fechas.last, inicio: inicio));
    }
    return [for (final f in fechas) '${f.day}/${f.month}/${f.year}'];
  }

  test('mensual el día 31: se ajusta al último día y vuelve al 31', () {
    expect(
      serie(const Repeticion(Frecuencia.mensual), DateTime(2026, 12, 31), 5),
      ['31/12/2026', '31/1/2027', '28/2/2027', '31/3/2027', '30/4/2027'],
    );
  });

  test('mensual en año bisiesto y cada 2 meses', () {
    expect(
      serie(const Repeticion(Frecuencia.mensual), DateTime(2028, 1, 30), 3),
      ['30/1/2028', '29/2/2028', '30/3/2028'],
    );
    expect(
      serie(const Repeticion(Frecuencia.mensual, 2), DateTime(2026, 11, 15), 3),
      ['15/11/2026', '15/1/2027', '15/3/2027'],
    );
  });

  test('anual el 29 de febrero', () {
    expect(
      serie(const Repeticion(Frecuencia.anual), DateTime(2028, 2, 29), 5),
      ['29/2/2028', '28/2/2029', '28/2/2030', '28/2/2031', '29/2/2032'],
    );
  });

  test('semanal y diaria cruzando el cambio de hora', () {
    // El 25 de octubre de 2026 se atrasa la hora en España.
    expect(
      serie(const Repeticion(Frecuencia.semanal), DateTime(2026, 10, 19), 3),
      ['19/10/2026', '26/10/2026', '2/11/2026'],
    );
    final dias = serie(
      const Repeticion(Frecuencia.diaria),
      DateTime(2026, 10, 24),
      3,
    );
    expect(dias, ['24/10/2026', '25/10/2026', '26/10/2026']);
    // Y siempre a medianoche.
    final lunes = const Repeticion(Frecuencia.semanal)
        .siguiente(DateTime(2026, 10, 19), inicio: DateTime(2026, 10, 19));
    expect(lunes.hour, 0);
  });

  test('textos', () {
    const mensual = Repeticion(Frecuencia.mensual);
    expect(mensual.texto, 'Cada mes');
    expect(const Repeticion(Frecuencia.semanal, 2).texto, 'Cada 2 semanas');
    expect(mensual.describir(DateTime(2026, 11, 1)), 'Cada mes, el día 1');
    expect(
      mensual.describir(DateTime(2026, 10, 31)),
      'Cada mes, el día 31 (o el último del mes)',
    );
    expect(
      const Repeticion(Frecuencia.semanal).describir(DateTime(2026, 10, 26)),
      'Cada semana, los lunes',
    );
    expect(
      const Repeticion(Frecuencia.anual).describir(DateTime(2027, 3, 5)),
      'Cada año, el 5 de marzo',
    );
  });

  test('equivalente mensual', () {
    expect(const Repeticion(Frecuencia.mensual).alMes(999), 999);
    expect(const Repeticion(Frecuencia.anual).alMes(12000), 1000);
    expect(const Repeticion(Frecuencia.mensual, 2).alMes(1000), 500);
    expect(const Repeticion(Frecuencia.semanal).alMes(700), 3044);
  });
}
