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
      expect(formatearImporte(123456), '1.234,56 €');
      expect(formatearImporte(5), '0,05 €');
      expect(formatearImporte(100000000), '1.000.000,00 €');
    });

    test('signos', () {
      expect(formatearImporte(-1250), '${signoMenos}12,50 €');
      expect(formatearImporte(1250, conSigno: true), '+12,50 €');
      expect(formatearImporte(0, conSigno: true), '0,00 €');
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
