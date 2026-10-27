import 'dinero.dart';
import 'fraccion.dart';

/// Operaciones del teclado. [simbolo] es lo que se ve en pantalla.
enum Operador {
  sumar('+'),
  restar(signoMenos),
  multiplicar('×'),
  dividir('÷');

  const Operador(this.simbolo);
  final String simbolo;
}

/// Lógica de la calculadora de la pantalla de añadir movimiento.
///
/// No sabe nada de la interfaz, solo de texto y números: así se puede probar
/// con tests normales (test/calculadora_test.dart).
///
/// La expresión se guarda como dos listas: [_numeros] y [_operadores], con
/// una regla que siempre se cumple: hay un número más que operadores.
/// El último número puede estar vacío (justo después de pulsar un operador).
///
///   "12,5 + 3 ×"  →  números ["12,5", "3", ""]  operadores [+, ×]
class Calculadora {
  Calculadora();

  /// Empieza con un importe ya escrito (para editar un movimiento).
  factory Calculadora.desdeCentimos(int centimos) =>
      Calculadora()..cargar(centimos);

  /// Hasta 9.999.999,99: de sobra para un gasto personal.
  static const maxCifrasEnteras = 7;
  static const maxDecimales = 2;
  static const maxOperadores = 12;

  /// Por encima de mil millones de euros consideramos el resultado inválido.
  static final _maxCentimos = BigInt.from(100000000000);

  final List<String> _numeros = [''];
  final List<Operador> _operadores = [];

  String get _actual => _numeros.last;
  set _actual(String valor) => _numeros[_numeros.length - 1] = valor;

  bool get estaVacia => _operadores.isEmpty && _actual.isEmpty;

  /// Hay al menos una operación completa ("12 + 3"), así que tiene sentido
  /// enseñar el resultado aparte.
  bool get tieneOperacion => _operadores.isNotEmpty && _actual.isNotEmpty;

  /// Añade una cifra. Devuelve false si no se puede (para vibrar distinto).
  bool digito(String cifra) {
    assert(RegExp(r'^\d$').hasMatch(cifra));
    final partes = _actual.split(',');
    if (partes.length == 2) {
      if (partes[1].length >= maxDecimales) return false;
    } else if (partes[0].length >= maxCifrasEnteras) {
      return false;
    }
    // Evita ceros a la izquierda: "0" + "5" → "5".
    _actual = _actual == '0' ? cifra : _actual + cifra;
    return true;
  }

  bool coma() {
    if (_actual.contains(',')) return false;
    _actual = _actual.isEmpty ? '0,' : '$_actual,';
    return true;
  }

  bool operador(Operador op) {
    if (_actual.isEmpty) {
      // Sin número delante: si ya había un operador, se sustituye.
      if (_operadores.isEmpty) return false;
      _operadores[_operadores.length - 1] = op;
      return true;
    }
    if (_operadores.length >= maxOperadores) return false;
    // "12," + "+" → "12 +"
    if (_actual.endsWith(',')) {
      _actual = _actual.substring(0, _actual.length - 1);
    }
    _operadores.add(op);
    _numeros.add('');
    return true;
  }

  bool borrar() {
    if (_actual.isNotEmpty) {
      _actual = _actual.substring(0, _actual.length - 1);
      return true;
    }
    if (_operadores.isEmpty) return false;
    _operadores.removeLast();
    _numeros.removeLast();
    return true;
  }

  void limpiar() {
    _numeros
      ..clear()
      ..add('');
    _operadores.clear();
  }

  /// Sustituye lo escrito por un importe: 1250 → "12,50", 700 → "7".
  void cargar(int centimos) {
    limpiar();
    final euros = centimos ~/ 100;
    final resto = centimos % 100;
    _actual = resto == 0
        ? '$euros'
        : '$euros,${resto.toString().padLeft(2, '0')}';
  }

  /// Resultado en céntimos, o null si la expresión no se puede calcular
  /// (vacía, división entre cero o demasiado grande).
  ///
  /// Respeta la prioridad: primero × y ÷, después + y −.
  int? get resultado {
    // Si termina en operador ("12 +"), se ignora ese último operador.
    final numeros = _actual.isEmpty
        ? _numeros.sublist(0, _numeros.length - 1)
        : _numeros;
    if (numeros.isEmpty || numeros.first.isEmpty) return null;
    final operadores = _operadores.sublist(0, numeros.length - 1);

    // 1ª pasada: multiplicaciones y divisiones, de izquierda a derecha.
    final terminos = [Fraccion.desdeTexto(numeros.first)];
    final sumasYRestas = <Operador>[];
    for (var i = 0; i < operadores.length; i++) {
      final valor = Fraccion.desdeTexto(numeros[i + 1]);
      switch (operadores[i]) {
        case Operador.multiplicar:
          terminos.last = terminos.last * valor;
        case Operador.dividir:
          if (valor.esCero) return null;
          terminos.last = terminos.last / valor;
        case Operador.sumar || Operador.restar:
          sumasYRestas.add(operadores[i]);
          terminos.add(valor);
      }
    }

    // 2ª pasada: sumas y restas.
    var total = terminos.first;
    for (var i = 0; i < sumasYRestas.length; i++) {
      total = sumasYRestas[i] == Operador.sumar
          ? total + terminos[i + 1]
          : total - terminos[i + 1];
    }

    final centimos = total.aCentimos();
    if (centimos.abs() > _maxCentimos) return null;
    return centimos.toInt();
  }

  /// Texto para la pantalla, con separador de miles: "1.234,5 + 3".
  String get texto {
    final buffer = StringBuffer(_formatearNumero(_numeros.first));
    for (var i = 0; i < _operadores.length; i++) {
      buffer.write(' ${_operadores[i].simbolo} ');
      buffer.write(_formatearNumero(_numeros[i + 1]));
    }
    return buffer.toString().trimRight();
  }

  static String _formatearNumero(String numero) {
    if (numero.isEmpty) return '';
    final partes = numero.split(',');
    final entera = agruparMiles(partes[0]);
    return partes.length > 1 ? '$entera,${partes[1]}' : entera;
  }
}
