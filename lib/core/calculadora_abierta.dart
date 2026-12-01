/// Lo único que el router necesita saber de la calculadora abierta: si
/// está vacía (sin importe escrito). Con eso decide si un enlace o un aviso
/// de Apple Pay puede sustituirla o si tiene que respetarla.
///
/// La pantalla de la calculadora se apunta aquí al abrirse y se borra al
/// cerrarse. No es estado de Riverpod porque el router es global y lo
/// consulta fuera del árbol de widgets.
abstract final class CalculadoraAbierta {
  static bool Function()? _estaVacia;

  /// La calculadora que se acaba de abrir. Si había otra (al sustituirla),
  /// manda la nueva.
  static void registrar(bool Function() estaVacia) => _estaVacia = estaVacia;

  /// Al cerrarse. Solo borra si sigue siendo la registrada: al sustituir
  /// una calculadora por otra, la nueva se registra antes de que la vieja
  /// se cierre. (Dos referencias al mismo método del mismo objeto son
  /// iguales con ==.)
  static void quitar(bool Function() estaVacia) {
    if (_estaVacia == estaVacia) _estaVacia = null;
  }

  /// Hay una calculadora abierta y no tiene nada escrito.
  static bool get estaVacia => _estaVacia?.call() ?? false;
}
