import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tino/features/inicio/disposicion_anillo.dart';

void main() {
  // Tamaños aproximados de la zona del anillo (en puntos) en distintos
  // iPhone, descontando cabecera, saldo, botones y áreas seguras.
  const pantallas = {
    'iPhone SE': Size(375, 400),
    'iPhone 13 mini': Size(375, 500),
    'iPhone 17': Size(402, 560),
    'iPhone 17 Pro Max': Size(440, 640),
  };

  for (final MapEntry(key: nombre, value: area) in pantallas.entries) {
    test('$nombre: 10 categorías caben sin pisarse ni salirse', () {
      final d = DisposicionAnillo.calcular(area, 10);
      final mitad = d.tamanoIcono / 2;

      expect(d.hayDesbordamiento, isFalse);
      expect(d.posiciones, hasLength(10));
      expect(d.tamanoIcono, greaterThanOrEqualTo(44)); // mínimo de Apple

      for (final (i, p) in d.posiciones.indexed) {
        // Dentro del área.
        expect(p.dx - mitad, greaterThanOrEqualTo(0));
        expect(p.dy - mitad, greaterThanOrEqualTo(0));
        expect(p.dx + mitad, lessThanOrEqualTo(area.width));
        expect(p.dy + mitad, lessThanOrEqualTo(area.height));
        // Sin tocar el anillo.
        expect((p - d.centro).distance - mitad, greaterThan(d.radioAnillo));
        // Sin tocar al icono siguiente.
        final siguiente = d.posiciones[(i + 1) % d.posiciones.length];
        expect((p - siguiente).distance, greaterThan(d.tamanoIcono));
      }
    });
  }

  test('con muchas categorías aparece el botón "Más"', () {
    final d = DisposicionAnillo.calcular(const Size(375, 500), 40);
    expect(d.hayDesbordamiento, isTrue);
    expect(d.posiciones.length, lessThan(40));
  });

  test('sin categorías no hay posiciones', () {
    final d = DisposicionAnillo.calcular(const Size(375, 500), 0);
    expect(d.posiciones, isEmpty);
    expect(d.radioAnillo, greaterThan(0));
  });
}
