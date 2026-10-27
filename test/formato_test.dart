import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tino/core/utils/dinero.dart';
import 'package:tino/core/utils/fechas.dart';
import 'package:tino/core/utils/texto.dart';
import 'package:tino/data/models/periodo.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  group('formatearImporte', () {
    test('formato español con miles desde 1.000', () {
      expect(formatearImporte(123456), '1.234,56\u00A0€');
      expect(formatearImporte(5), '0,05\u00A0€');
      expect(formatearImporte(100000000), '1.000.000,00\u00A0€');
    });

    test('signos', () {
      expect(formatearImporte(-1250), '${signoMenos}12,50\u00A0€');
      expect(formatearImporte(1250, conSigno: true), '+12,50\u00A0€');
      expect(formatearImporte(0, conSigno: true), '0,00\u00A0€');
    });
  });

  group('parsearImporte', () {
    test('formato español', () {
      expect(parsearImporte('1.234,56'), 123456);
      expect(parsearImporte('1234,5'), 123450);
      expect(parsearImporte('12'), 1200);
      expect(parsearImporte(' 7,05 € '), 705);
    });

    test('punto como decimal o como miles', () {
      expect(parsearImporte('12.5'), 1250);
      expect(parsearImporte('12.50'), 1250);
      expect(parsearImporte('1.234'), 123400);
      expect(parsearImporte('1.234.567'), 123456700);
    });

    test('negativos', () {
      expect(parsearImporte('-50'), -5000);
      expect(parsearImporte('${signoMenos}1.000,00'), -100000);
    });

    test('textos no válidos', () {
      expect(parsearImporte(''), isNull);
      expect(parsearImporte('abc'), isNull);
      expect(parsearImporte('1,234'), isNull); // tres decimales
      expect(parsearImporte('1,2,3'), isNull);
    });

    test('ida y vuelta con importeParaEditar', () {
      for (final c in [0, 5, 123456, -98765]) {
        expect(parsearImporte(importeParaEditar(c)), c);
      }
    });
  });

  group('Periodo', () {
    // Martes 27 de octubre de 2026.
    final martes = DateTime(2026, 10, 27, 18, 30);

    test('la semana empieza en lunes', () {
      final semana = Periodo.de(TipoPeriodo.semana, martes);
      expect(semana.inicio, DateTime(2026, 10, 26));
      expect(semana.fin, DateTime(2026, 11, 2));
    });

    test('un domingo pertenece a la semana que empezó el lunes anterior', () {
      final semana = Periodo.de(TipoPeriodo.semana, DateTime(2026, 11, 1));
      expect(semana.inicio, DateTime(2026, 10, 26));
    });

    test('mes y navegación (cruzando de año)', () {
      final mes = Periodo.de(TipoPeriodo.mes, DateTime(2026, 12, 15));
      expect(mes.inicio, DateTime(2026, 12));
      expect(mes.fin, DateTime(2027, 1));
      expect(mes.siguiente().inicio, DateTime(2027, 1));
      expect(mes.anterior().inicio, DateTime(2026, 11));
    });

    test('contiene: inicio incluido, fin excluido', () {
      final mes = Periodo.de(TipoPeriodo.mes, martes);
      expect(mes.contiene(DateTime(2026, 10, 1)), isTrue);
      expect(mes.contiene(DateTime(2026, 11, 1)), isFalse);
    });

    test('rango personalizado se desplaza su duración', () {
      final rango = Periodo.rango(
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 10),
      );
      final siguiente = rango.siguiente();
      expect(siguiente.inicio, DateTime(2026, 10, 11));
      expect(siguiente.fin, DateTime(2026, 10, 21));
    });

    test('cambiarTipo usa hoy si se está viendo el presente', () {
      final mes = Periodo.de(TipoPeriodo.mes, martes);
      final semana = mes.cambiarTipo(TipoPeriodo.semana, ahora: martes);
      expect(semana.inicio, DateTime(2026, 10, 26));
    });

    test('cambiarTipo usa el inicio si se está viendo otro periodo', () {
      final marzo = Periodo.de(TipoPeriodo.mes, DateTime(2026, 3, 10));
      final semana = marzo.cambiarTipo(TipoPeriodo.semana, ahora: martes);
      // 1 de marzo de 2026 es domingo: su semana empieza el lunes 23 feb.
      expect(semana.inicio, DateTime(2026, 2, 23));
    });

    test('de semana a mes va al mes con más días de esa semana', () {
      // Semana del 31 ago al 6 sep de 2026 → septiembre.
      final semana = Periodo.de(TipoPeriodo.semana, DateTime(2026, 9, 1));
      expect(semana.inicio, DateTime(2026, 8, 31));
      final mes = semana.cambiarTipo(TipoPeriodo.mes, ahora: martes);
      expect(mes.inicio, DateTime(2026, 9));
    });

    test('conFecha mantiene el tipo y la duración de un rango', () {
      final rango = Periodo.rango(DateTime(2026, 1, 1), DateTime(2026, 1, 7));
      final hoy = rango.conFecha(martes);
      expect(hoy.inicio, DateTime(2026, 10, 21));
      expect(hoy.fin, DateTime(2026, 10, 28));
      expect(
        Periodo.de(TipoPeriodo.anio, DateTime(2020)).conFecha(martes).inicio,
        DateTime(2026),
      );
    });

    test('títulos', () {
      expect(
        Periodo.de(TipoPeriodo.mes, martes).titulo(ahora: martes),
        'Octubre 2026',
      );
      expect(
        Periodo.de(TipoPeriodo.semana, martes).titulo(ahora: martes),
        '26 oct – 1 nov',
      );
      expect(Periodo.de(TipoPeriodo.dia, martes).titulo(ahora: martes), 'Hoy');
      expect(
        Periodo.de(TipoPeriodo.anio, martes).titulo(ahora: martes),
        '2026',
      );
      expect(Periodo.de(TipoPeriodo.todo).titulo(), 'Todo');
    });
  });

  group('fechas y texto', () {
    final hoy = DateTime(2026, 10, 27);

    test('etiquetas relativas', () {
      expect(etiquetaDiaLarga(DateTime(2026, 10, 26, 9), ahora: hoy), 'Ayer');
      expect(
        etiquetaDiaLarga(DateTime(2026, 10, 20), ahora: hoy),
        'Martes, 20 de octubre',
      );
    });

    test('diasEntre no se equivoca con el cambio de hora (25 oct 2026)', () {
      expect(diasEntre(DateTime(2026, 10, 24), DateTime(2026, 10, 26)), 2);
    });

    test('normalizarTexto quita tildes y mayúsculas', () {
      expect(normalizarTexto(' Nómina '), 'nomina');
      expect(normalizarTexto('COMIDA/SÚPER'), 'comida/super');
    });
  });
}
