import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/utils/calculadora.dart';

/// Escribe una expresión como si se pulsaran las teclas una a una.
Calculadora teclear(String teclas) {
  final c = Calculadora();
  for (final t in teclas.split('')) {
    switch (t) {
      case ',':
        c.coma();
      case '+':
        c.operador(Operador.sumar);
      case '-':
        c.operador(Operador.restar);
      case '*':
        c.operador(Operador.multiplicar);
      case '/':
        c.operador(Operador.dividir);
      case '<':
        c.borrar();
      default:
        c.digito(t);
    }
  }
  return c;
}

void main() {
  group('resultado', () {
    test('importe simple', () {
      expect(teclear('12,5').resultado, 1250);
      expect(teclear('7').resultado, 700);
    });

    test('suma con decimales (el ejemplo 12,50+3,20)', () {
      expect(teclear('12,50+3,20').resultado, 1570);
    });

    test('0,1 + 0,2 da exactamente 0,30', () {
      expect(teclear('0,1+0,2').resultado, 30);
    });

    test('respeta la prioridad de × y ÷', () {
      expect(teclear('2+3*4').resultado, 1400);
      expect(teclear('10-6/2').resultado, 700);
    });

    test('10 ÷ 3 × 3 da 10 (aritmética exacta)', () {
      expect(teclear('10/3*3').resultado, 1000);
    });

    test('redondea a céntimos alejándose del cero', () {
      expect(teclear('10/3').resultado, 333);
      expect(teclear('2/3').resultado, 67);
      expect(teclear('0,05/2').resultado, 3); // 0,025 → 0,03
    });

    test('ignora un operador al final', () {
      expect(teclear('12+').resultado, 1200);
    });

    test('dividir entre cero no se puede calcular', () {
      expect(teclear('5/0').resultado, isNull);
    });

    test('vacío no tiene resultado', () {
      expect(Calculadora().resultado, isNull);
    });

    test('puede dar negativo (la pantalla lo rechaza al guardar)', () {
      expect(teclear('5-10').resultado, -500);
    });
  });

  group('entrada', () {
    test('máximo dos decimales', () {
      final c = teclear('1,234');
      expect(c.texto, '1,23');
    });

    test('máximo de cifras enteras', () {
      expect(teclear('123456789').texto, '1.234.567');
    });

    test('sin ceros a la izquierda', () {
      expect(teclear('007').texto, '7');
    });

    test('coma sin número delante pone 0,', () {
      expect(teclear(',5').texto, '0,5');
    });

    test('dos operadores seguidos: el segundo sustituye al primero', () {
      final c = teclear('5+*2');
      expect(c.texto, '5 × 2');
      expect(c.resultado, 1000);
    });

    test('no empieza por operador', () {
      expect(teclear('+').estaVacia, isTrue);
    });

    test('borrar quita cifras y operadores', () {
      expect(teclear('12+3<<').texto, '12');
    });

    test('texto con separador de miles y operadores', () {
      expect(teclear('1234,5+3').texto, '1.234,5 + 3');
    });

    test('tieneOperacion solo con una operación completa', () {
      expect(teclear('12').tieneOperacion, isFalse);
      expect(teclear('12+').tieneOperacion, isFalse);
      expect(teclear('12+3').tieneOperacion, isTrue);
    });

    test('cargar sustituye lo escrito', () {
      final c = teclear('5+3');
      c.cargar(1999);
      expect(c.texto, '19,99');
      expect(c.resultado, 1999);
    });

    test('desdeCentimos', () {
      expect(Calculadora.desdeCentimos(1250).texto, '12,50');
      expect(Calculadora.desdeCentimos(700).texto, '7');
    });
  });
}
