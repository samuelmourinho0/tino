/// Enlaces tino:// (para los Atajos de iOS y, más adelante, el widget).
///
/// Todo son funciones puras: reciben una URI y devuelven qué hacer. El
/// router (core/router.dart) las usa para convertir el enlace en una ruta
/// normal de la app.
library;

/// Lo que pide un enlace tino://.
sealed class AccionEnlace {
  const AccionEnlace();
}

/// tino://nuevo, con o sin ?categoria=…: abrir la calculadora.
class AbrirNuevo extends AccionEnlace {
  const AbrirNuevo({this.categoria});

  /// Nombre de la categoría tal como viene (ya descodificado y sin
  /// espacios a los lados). La calculadora la busca sin mayúsculas ni
  /// tildes. Null si no viene o viene vacía.
  final String? categoria;

  @override
  bool operator ==(Object other) =>
      other is AbrirNuevo && other.categoria == categoria;

  @override
  int get hashCode => categoria.hashCode;

  @override
  String toString() => 'AbrirNuevo(categoria: $categoria)';
}

/// Cualquier otro tino://… : se abre la pantalla principal sin más.
class EnlaceDesconocido extends AccionEnlace {
  const EnlaceDesconocido();

  @override
  bool operator ==(Object other) => other is EnlaceDesconocido;

  @override
  int get hashCode => 0;
}

/// Qué pide [uri], o null si no es un enlace tino:// (las rutas internas
/// de la app, como /movimientos, no son enlaces).
///
/// "nuevo" puede llegar de tres formas y todas valen igual:
/// - `tino://nuevo` → "nuevo" es el host y el path está vacío.
/// - `tino://nuevo/` → host "nuevo" y path "/".
/// - `tino:///nuevo` → host vacío y path "/nuevo".
AccionEnlace? interpretarEnlace(Uri uri) {
  if (uri.scheme.toLowerCase() != 'tino') return null;

  // Host y path juntos, sin barras sobrantes: "nuevo" en los tres casos.
  final destino = [
    uri.host,
    ...uri.pathSegments,
  ].where((parte) => parte.isNotEmpty).join('/').toLowerCase();
  if (destino != 'nuevo') return const EnlaceDesconocido();

  // queryParameters ya descodifica "%2F" → "/", "%C3%BA" → "ú" y "+" → " ".
  final categoria = _sinMarcasCombinadas(uri.queryParameters['categoria'] ?? '')
      .trim();
  return AbrirNuevo(categoria: categoria.isEmpty ? null : categoria);
}

/// Ruta interna a la que llevar un enlace, o null si [uri] no es un
/// enlace tino:// (entonces no hay nada que cambiar).
///
/// [actual] es la ruta que se está viendo: si ya es la calculadora (nueva
/// o editando), ningún enlace la toca, para no perder lo que estuvieras
/// escribiendo; se devuelve la misma ruta.
String? rutaParaEnlace(Uri uri, {required Uri? actual}) {
  final accion = interpretarEnlace(uri);
  if (accion == null) return null;
  if (actual != null && esCalculadora(actual)) return actual.toString();
  switch (accion) {
    case EnlaceDesconocido():
      return '/';
    case AbrirNuevo(:final categoria):
      // /nuevo cuelga de '/', así que debajo queda la principal: al
      // guardar o cerrar se vuelve a ella.
      return Uri(
        path: '/nuevo',
        queryParameters: categoria == null ? null : {'categoria': categoria},
      ).toString();
  }
}

/// La calculadora está abierta: apuntando uno nuevo (/nuevo) o editando
/// uno (/movimiento/12).
bool esCalculadora(Uri ruta) =>
    ruta.path == '/nuevo' || ruta.path.startsWith('/movimiento/');

/// Quita los acentos "sueltos" (marcas combinadas, U+0300-U+036F). Algunas
/// apps escriben "ú" como "u" + "´" en dos caracteres; así "Súper" se
/// queda en "Super" y la búsqueda sin tildes de la calculadora lo
/// encuentra igual.
String _sinMarcasCombinadas(String texto) =>
    texto.replaceAll(RegExp(r'[\u0300-\u036f]'), '');
