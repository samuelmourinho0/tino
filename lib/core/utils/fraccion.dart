/// Número racional exacto (numerador / denominador).
///
/// La calculadora trabaja con fracciones en vez de `double` para que las
/// cuentas sean exactas: 10 ÷ 3 × 3 da 10 y no 9,99. Solo se redondea una
/// vez, al final, al pasar a céntimos. Usamos `BigInt` para que una
/// multiplicación grande nunca se desborde.
class Fraccion {
  Fraccion._(this.numerador, this.denominador);

  /// Crea la fracción simplificada y con el denominador siempre positivo.
  factory Fraccion(BigInt numerador, BigInt denominador) {
    if (denominador == BigInt.zero) {
      throw ArgumentError('El denominador no puede ser cero');
    }
    if (denominador.isNegative) {
      numerador = -numerador;
      denominador = -denominador;
    }
    final divisor = numerador.gcd(denominador);
    if (divisor > BigInt.one) {
      numerador = numerador ~/ divisor;
      denominador = denominador ~/ divisor;
    }
    return Fraccion._(numerador, denominador);
  }

  /// Convierte el texto de la calculadora ("12,5", "7", "3,") en fracción.
  factory Fraccion.desdeTexto(String texto) {
    final partes = texto.split(',');
    final entera = partes[0].isEmpty ? '0' : partes[0];
    final decimales = partes.length > 1 ? partes[1] : '';
    // "12,50" → 1250 / 100
    return Fraccion(
      BigInt.parse('$entera$decimales'),
      BigInt.from(10).pow(decimales.length),
    );
  }

  final BigInt numerador;
  final BigInt denominador;

  bool get esCero => numerador == BigInt.zero;

  Fraccion operator +(Fraccion o) => Fraccion(
    numerador * o.denominador + o.numerador * denominador,
    denominador * o.denominador,
  );

  Fraccion operator -(Fraccion o) => Fraccion(
    numerador * o.denominador - o.numerador * denominador,
    denominador * o.denominador,
  );

  Fraccion operator *(Fraccion o) =>
      Fraccion(numerador * o.numerador, denominador * o.denominador);

  Fraccion operator /(Fraccion o) =>
      Fraccion(numerador * o.denominador, denominador * o.numerador);

  /// Redondea a céntimos: la mitad se aleja del cero (2,345 → 2,35).
  BigInt aCentimos() {
    final n = numerador * BigInt.from(100);
    final cociente = n ~/ denominador; // trunca hacia el cero
    final resto = n.remainder(denominador);
    if (resto.abs() * BigInt.two >= denominador) {
      return cociente + (n.isNegative ? -BigInt.one : BigInt.one);
    }
    return cociente;
  }

  @override
  bool operator ==(Object other) =>
      other is Fraccion &&
      other.numerador == numerador &&
      other.denominador == denominador;

  @override
  int get hashCode => Object.hash(numerador, denominador);

  @override
  String toString() => '$numerador/$denominador';
}
