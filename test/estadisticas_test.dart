import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/utils/fechas.dart';
import 'package:tino/data/models/estadisticas.dart';
import 'package:tino/data/models/periodo.dart';

import 'ayudantes.dart';

void main() {
  setUpAll(prepararTests);

  /// "1/10/2026" (sin hora) para comparar fechas con facilidad.
  String d(DateTime f) => '${f.day}/${f.month}/${f.year}';
  String tramo(Tramo t) => '${d(t.desde)}-${d(t.hasta)}';

  // Un "ahora" muy lejos en el futuro: así cualquier periodo de 2026-2028
  // ya ha terminado y se compara entero.
  final futuro = DateTime(2030, 6, 1);

  group('periodo anterior equivalente (periodos terminados)', () {
    PlanComparativa plan(Periodo p) => PlanComparativa.para(p, ahora: futuro)!;

    test('día: cambio de año y 29 de febrero', () {
      final ano = plan(Periodo.de(TipoPeriodo.dia, DateTime(2027, 1, 1)));
      expect(tramo(ano.anterior), '31/12/2026-1/1/2027');
      final bisiesto = plan(Periodo.de(TipoPeriodo.dia, DateTime(2028, 3, 1)));
      expect(tramo(bisiesto.anterior), '29/2/2028-1/3/2028');
      expect(ano.recortado, isFalse);
      // En mitad de una frase: "Comparado con jueves, 31 de diciembre…".
      expect(ano.describirAnterior(ahora: futuro), startsWith('jueves'));
    });

    test('semana: de lunes a domingo, cruzando meses y el cambio de hora', () {
      // 2-8 nov 2026 → 26 oct-1 nov (cruza de octubre a noviembre).
      final p = plan(Periodo.de(TipoPeriodo.semana, DateTime(2026, 11, 4)));
      expect(tramo(p.actual), '2/11/2026-9/11/2026');
      expect(tramo(p.anterior), '26/10/2026-2/11/2026');
      // El 25 oct 2026 se atrasa la hora: la semana del 19 sigue teniendo
      // 7 días de calendario y empieza a medianoche.
      final cambio = plan(
        Periodo.de(TipoPeriodo.semana, DateTime(2026, 10, 28)),
      );
      expect(tramo(cambio.anterior), '19/10/2026-26/10/2026');
      expect(cambio.anterior.desde.weekday, DateTime.monday);
      expect(cambio.anterior.desde.hour, 0);
      expect(diasEntre(cambio.anterior.desde, cambio.anterior.hasta), 7);
    });

    test('mes: febrero, cambio de año', () {
      expect(
        tramo(plan(Periodo.de(TipoPeriodo.mes, DateTime(2027, 3))).anterior),
        '1/2/2027-1/3/2027',
      );
      expect(
        tramo(plan(Periodo.de(TipoPeriodo.mes, DateTime(2027, 1))).anterior),
        '1/12/2026-1/1/2027',
      );
    });

    test('año y rango de la misma duración justo antes', () {
      expect(
        tramo(plan(Periodo.de(TipoPeriodo.anio, DateTime(2027))).anterior),
        '1/1/2026-1/1/2027',
      );
      final rango = plan(
        Periodo.rango(DateTime(2026, 11, 10), DateTime(2026, 11, 16)),
      );
      expect(tramo(rango.anterior), '3/11/2026-10/11/2026');
    });

    test('"Todo" no tiene comparativa', () {
      expect(
        PlanComparativa.para(Periodo.de(TipoPeriodo.todo), ahora: futuro),
        isNull,
      );
    });
  });

  group('comparación justa con un periodo en curso', () {
    test('mes a medias: 1-15 nov frente a 1-15 oct', () {
      final ahora = DateTime(2026, 11, 15, 18, 30);
      final p = PlanComparativa.para(
        Periodo.de(TipoPeriodo.mes, ahora),
        ahora: ahora,
      )!;
      expect(p.enCurso, isTrue);
      expect(tramo(p.actual), '1/11/2026-16/11/2026');
      expect(tramo(p.anterior), '1/10/2026-16/10/2026');
      expect(p.recortado, isTrue);
      expect(p.describirAnterior(ahora: ahora), '1 – 15 oct');
      expect(p.etiquetaAnteriorCompleto, 'Octubre completo');
    });

    test('31 de marzo frente a febrero: se recorta a su último día', () {
      final ahora = DateTime(2027, 3, 31);
      final p = PlanComparativa.para(
        Periodo.de(TipoPeriodo.mes, ahora),
        ahora: ahora,
      )!;
      expect(tramo(p.anterior), '1/2/2027-1/3/2027');
      // Febrero entero: ya no hace falta enseñar "Febrero completo".
      expect(p.recortado, isFalse);
      // En un año bisiesto, el 28 de marzo deja fuera el 29 de febrero.
      final bisiesto = PlanComparativa.para(
        Periodo.de(TipoPeriodo.mes, DateTime(2028, 3, 28)),
        ahora: DateTime(2028, 3, 28),
      )!;
      expect(tramo(bisiesto.anterior), '1/2/2028-29/2/2028');
      expect(bisiesto.recortado, isTrue);
    });

    test('semana, año y rango en curso', () {
      // Miércoles 28 oct: lunes-miércoles frente a lunes-miércoles.
      final semana = PlanComparativa.para(
        Periodo.de(TipoPeriodo.semana, DateTime(2026, 10, 28)),
        ahora: DateTime(2026, 10, 28, 9),
      )!;
      expect(tramo(semana.actual), '26/10/2026-29/10/2026');
      expect(tramo(semana.anterior), '19/10/2026-22/10/2026');
      expect(semana.etiquetaAnteriorCompleto, 'Semana anterior completa');

      // 29 feb 2028 frente al 28 feb 2027.
      final anio = PlanComparativa.para(
        Periodo.de(TipoPeriodo.anio, DateTime(2028)),
        ahora: DateTime(2028, 2, 29),
      )!;
      expect(tramo(anio.anterior), '1/1/2027-1/3/2027');
      expect(anio.etiquetaAnteriorCompleto, '2027 completo');

      final rango = PlanComparativa.para(
        Periodo.rango(DateTime(2026, 11, 1), DateTime(2026, 11, 14)),
        ahora: DateTime(2026, 11, 3),
      )!;
      expect(tramo(rango.actual), '1/11/2026-4/11/2026');
      expect(tramo(rango.anterior), '18/10/2026-21/10/2026');
    });

    test('hoy (periodo día) se compara con ayer entero', () {
      final ahora = DateTime(2026, 11, 2, 12);
      final p = PlanComparativa.para(
        Periodo.de(TipoPeriodo.dia, ahora),
        ahora: ahora,
      )!;
      expect(p.enCurso, isFalse);
      expect(tramo(p.anterior), '1/11/2026-2/11/2026');
    });
  });

  group('diferencias y porcentajes', () {
    test('con el anterior a 0 no hay porcentaje', () {
      expect(const Diferencia(5000, 0).porcentaje, isNull);
      expect(const Diferencia(5000, 0).centimos, 5000);
      expect(const Diferencia(15000, 10000).porcentaje, 50);
      // Un balance que pasa de \u2212100 € a +50 €: +150 % sobre 100 €.
      expect(const Diferencia(5000, -10000).porcentaje, 150);
    });

    test('formato', () {
      expect(formatearPorcentaje(50), '+50\u00A0%');
      expect(formatearPorcentaje(-4.5), '\u22124,5\u00A0%');
      expect(formatearPorcentaje(9.96), '+10\u00A0%');
      expect(formatearPorcentaje(0), '0\u00A0%');
      expect(porcentajeDe(2500, 10000), 25);
      expect(porcentajeDe(1, 0), 0);
    });
  });

  group('media diaria y proyección', () {
    test('días para la media', () {
      final noviembre = Periodo.de(TipoPeriodo.mes, DateTime(2026, 11));
      // En curso: hasta hoy incluido.
      expect(diasParaMedia(noviembre, ahora: DateTime(2026, 11, 15, 23)), 15);
      // Pasado: todos sus días.
      expect(diasParaMedia(noviembre, ahora: futuro), 30);
      expect(
        diasParaMedia(
          Periodo.de(TipoPeriodo.semana, DateTime(2026, 10, 21)),
          ahora: futuro,
        ),
        7,
      );
      // "Todo": desde el primer movimiento hasta hoy (con el cambio de hora
      // del 25 de octubre por medio).
      final todo = Periodo.de(TipoPeriodo.todo);
      expect(
        diasParaMedia(
          todo,
          ahora: DateTime(2026, 11, 2, 8),
          primerMovimiento: DateTime(2026, 10, 20, 22),
        ),
        14,
      );
      expect(diasParaMedia(todo, ahora: futuro), 0);
    });

    test('media redondeada al céntimo y sin dividir entre cero', () {
      expect(mediaDiaria(1000, 3), 333);
      expect(mediaDiaria(1001, 2), 501);
      expect(mediaDiaria(500, 0), isNull);
    });

    test('proyección a fin de mes', () {
      final ahora = DateTime(2026, 11, 10);
      final p = proyeccionFinDeMes(
        Periodo.de(TipoPeriodo.mes, ahora),
        gastoHastaHoy: 30000,
        ahora: ahora,
        limiteGlobal: 80000,
      )!;
      expect(p.total, 90000); // 300 € en 10 días → 900 € en 30
      expect(p.exceso, 10000); // te pasarías 100 €
      // Febrero de 2028 tiene 29 días.
      expect(
        proyeccionFinDeMes(
          Periodo.de(TipoPeriodo.mes, DateTime(2028, 2)),
          gastoHastaHoy: 1000,
          ahora: DateTime(2028, 2, 10),
        )!.total,
        2900,
      );
      // Solo para el mes actual.
      expect(
        proyeccionFinDeMes(
          Periodo.de(TipoPeriodo.mes, DateTime(2026, 10)),
          gastoHastaHoy: 1000,
          ahora: ahora,
        ),
        isNull,
      );
    });
  });

  group('evolución mensual', () {
    test('mes final del gráfico', () {
      final ahora = DateTime(2026, 11, 2);
      expect(
        d(mesFinalEvolucion(Periodo.de(TipoPeriodo.anio, ahora), ahora: ahora)),
        '1/11/2026',
      );
      expect(
        d(
          mesFinalEvolucion(
            Periodo.de(TipoPeriodo.anio, DateTime(2025)),
            ahora: ahora,
          ),
        ),
        '1/12/2025',
      );
      expect(
        d(mesFinalEvolucion(Periodo.de(TipoPeriodo.todo), ahora: ahora)),
        '1/11/2026',
      );
    });

    test('media mensual desde el primer movimiento', () {
      final serie = serieMensual({
        DateTime(2026, 10): const Totales(gastos: 28500, ingresos: 40000),
        DateTime(2026, 11): const Totales(gastos: 2000),
      }, DateTime(2026, 11));
      expect(serie, hasLength(12));
      expect(d(serie.first.mes), '1/12/2025');
      expect(serie.last.totales.gastos, 2000);
      // Solo octubre y noviembre (los 10 meses vacíos de antes no cuentan).
      expect(
        mediaMensualGastos(
          serie,
          primerMovimiento: DateTime(2026, 10, 27),
          ahora: DateTime(2026, 11, 2),
        ),
        15250,
      );
      expect(
        mediaMensualGastos(
          serie,
          primerMovimiento: null,
          ahora: DateTime(2026, 11, 2),
        ),
        isNull,
      );
    });

    test('escala y etiquetas del eje', () {
      expect(escalaEje(0), (maximo: 10000, intervalo: 2500));
      expect(escalaEje(28500), (maximo: 30000, intervalo: 10000));
      expect(escalaEje(123456), (maximo: 150000, intervalo: 50000));
      expect(formatearEje(85000), '850\u00A0€');
      expect(formatearEje(120000), '1,2\u00A0mil\u00A0€');
      expect(formatearEje(200000), '2\u00A0mil\u00A0€');
      expect(formatearEje(0), '0\u00A0€');
    });
  });
}
