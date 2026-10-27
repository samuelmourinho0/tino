import 'dart:math' as math;
import 'dart:ui';

/// Geometría de la zona central de la pantalla principal: el anillo y los
/// iconos de categoría a su alrededor.
///
/// Todo se calcula a partir del espacio disponible ([area]), así que se
/// adapta solo a cualquier iPhone, del SE y el 13 mini al Pro Max.
///
/// Los iconos se colocan sobre una "superelipse" (una forma entre elipse y
/// rectángulo redondeado), repartidos a la misma distancia unos de otros.
/// Así aprovechan las esquinas y en pantallas altas se reparten en vertical.
class DisposicionAnillo {
  DisposicionAnillo._({
    required this.tamanoIcono,
    required this.centro,
    required this.radioAnillo,
    required this.grosorAnillo,
    required this.posiciones,
    required this.hayDesbordamiento,
  });

  factory DisposicionAnillo.calcular(Size area, int numIconos) {
    const margen = 6.0;
    final ladoCorto = math.min(area.width, area.height);

    // Iconos de al menos 44 pt (mínimo recomendado por Apple para tocar).
    final tamanoIcono = (ladoCorto * 0.135).clamp(44.0, 58.0);

    // Marco sobre el que van los CENTROS de los iconos. No dejamos que sea
    // mucho más alto que ancho para que los iconos no se alejen del anillo.
    final anchoMarco = area.width - margen * 2;
    final altoMarco = math.min(area.height - margen * 2, anchoMarco * 1.26);
    final semiejeX = anchoMarco / 2 - tamanoIcono / 2;
    final semiejeY = altoMarco / 2 - tamanoIcono / 2;

    // El anillo ocupa el hueco que queda dentro, con una separación.
    final radioAnillo = math.max(
      0.0,
      math.min(semiejeX, semiejeY) - tamanoIcono / 2 - tamanoIcono * 0.22,
    );
    final grosorAnillo = (radioAnillo * 0.19).clamp(14.0, 28.0);
    final centro = Offset(area.width / 2, area.height / 2);

    final contorno = _Contorno(semiejeX, semiejeY);
    // ¿Cuántos iconos caben sin pisarse? Si no caben todos, el último
    // hueco se usa para un botón "Más".
    final capacidad = (contorno.longitud / (tamanoIcono * 1.22)).floor();
    final hayDesbordamiento = numIconos > capacidad;
    final huecos = hayDesbordamiento ? capacidad : numIconos;

    final posiciones = [
      for (var i = 0; i < huecos; i++)
        centro + contorno.puntoA(contorno.longitud * i / huecos),
    ];

    return DisposicionAnillo._(
      tamanoIcono: tamanoIcono,
      centro: centro,
      radioAnillo: radioAnillo,
      grosorAnillo: grosorAnillo,
      posiciones: posiciones,
      hayDesbordamiento: hayDesbordamiento,
    );
  }

  final double tamanoIcono;
  final Offset centro;
  final double radioAnillo;
  final double grosorAnillo;

  /// Centro de cada icono, empezando arriba y en el sentido de las agujas
  /// del reloj (igual que las secciones del anillo).
  final List<Offset> posiciones;

  /// true si no caben todas las categorías: la última posición es para el
  /// botón "Más".
  final bool hayDesbordamiento;

  /// Radio del hueco central, donde van los totales.
  double get radioInterior => radioAnillo - grosorAnillo;
}

/// Contorno de la superelipse muestreado en muchos puntos, para poder
/// colocar iconos a distancias iguales a lo largo de él.
class _Contorno {
  _Contorno(double a, double b) {
    // |x/a|^n + |y/b|^n = 1. Con n = 2 es una elipse; cuanto mayor, más
    // se parece a un rectángulo.
    const n = 2.8;
    const muestras = 720;
    for (var i = 0; i <= muestras; i++) {
      // t = 0 arriba; avanza en el sentido de las agujas del reloj.
      final t = 2 * math.pi * i / muestras;
      final s = math.sin(t);
      final c = math.cos(t);
      final punto = Offset(
        a * s.sign * math.pow(s.abs(), 2 / n),
        -b * c.sign * math.pow(c.abs(), 2 / n),
      );
      if (_puntos.isNotEmpty) {
        _acumulado.add(_acumulado.last + (punto - _puntos.last).distance);
      }
      _puntos.add(punto);
    }
  }

  final _puntos = <Offset>[];
  final _acumulado = <double>[0];

  double get longitud => _acumulado.last;

  /// Punto que está a [distancia] del inicio recorriendo el contorno.
  Offset puntoA(double distancia) {
    var i = 1;
    while (i < _acumulado.length - 1 && _acumulado[i] < distancia) {
      i++;
    }
    final tramo = _acumulado[i] - _acumulado[i - 1];
    final t = tramo == 0 ? 0.0 : (distancia - _acumulado[i - 1]) / tramo;
    return Offset.lerp(_puntos[i - 1], _puntos[i], t)!;
  }
}
