/// Enlaces tino:// (para los Atajos de iOS, los avisos de Apple Pay y, más
/// adelante, el widget).
///
/// Todo son funciones puras: reciben una URI y devuelven qué hacer. El
/// router (core/router.dart) las usa para convertir el enlace en una ruta
/// normal de la app.
library;

import 'utils/dinero.dart';
import 'utils/texto.dart';

/// Máximo de caracteres de la nota: lo mismo que deja escribir el campo
/// "Nota" de la calculadora.
const largoMaximoNota = 120;

/// Lo que pide un enlace tino://.
sealed class AccionEnlace {
  const AccionEnlace();
}

/// tino://nuevo, con o sin parámetros: abrir la calculadora (rellena con
/// lo que traiga). Abrirla nunca guarda nada.
class AbrirNuevo extends AccionEnlace {
  const AbrirNuevo({
    this.categoria,
    this.importe,
    this.importeNoValido = false,
    this.nota,
    this.cuenta,
  });

  /// Nombre de la categoría tal como viene (ya descodificado y sin
  /// espacios a los lados). La calculadora la busca sin mayúsculas ni
  /// tildes. Null si no viene o viene vacía.
  final String? categoria;

  /// Importe en céntimos (siempre mayor que cero), o null si no viene o no
  /// vale.
  final int? importe;

  /// El enlace traía un importe pero no se entiende, es cero o negativo:
  /// se abre sin importe y se avisa.
  final bool importeNoValido;

  /// Nota (por ejemplo, el comercio), recortada y como mucho de
  /// [largoMaximoNota] caracteres.
  final String? nota;

  /// Nombre de la cuenta, con la misma regla que [categoria].
  final String? cuenta;

  @override
  bool operator ==(Object other) =>
      other is AbrirNuevo &&
      other.categoria == categoria &&
      other.importe == importe &&
      other.importeNoValido == importeNoValido &&
      other.nota == nota &&
      other.cuenta == cuenta;

  @override
  int get hashCode =>
      Object.hash(categoria, importe, importeNoValido, nota, cuenta);

  @override
  String toString() =>
      'AbrirNuevo(categoria: $categoria, importe: $importe, '
      'importeNoValido: $importeNoValido, nota: $nota, cuenta: $cuenta)';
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
///
/// Parámetros de tino://nuevo (todos opcionales y combinables):
/// - `categoria=Ocio`: por nombre, sin importar mayúsculas ni tildes.
/// - `importe=12.50` (o `12,5` o `12`): en euros, como mucho 2 decimales.
/// - `nota=Mercadona`: texto libre.
/// - `cuenta=ABANCA`: por nombre, como la categoría.
AccionEnlace? interpretarEnlace(Uri uri) {
  if (uri.scheme.toLowerCase() != 'tino') return null;

  // Host y path juntos, sin barras sobrantes: "nuevo" en los tres casos.
  final destino = [
    uri.host,
    ...uri.pathSegments,
  ].where((parte) => parte.isNotEmpty).join('/').toLowerCase();
  if (destino != 'nuevo') return const EnlaceDesconocido();

  // queryParameters ya descodifica "%2F" → "/", "%C3%BA" → "ú" y "+" → " ".
  // Con una codificación rota ("%E9" suelto) lanza un error: entonces se
  // abre la calculadora vacía, que es lo más seguro.
  final Map<String, String> parametros;
  try {
    parametros = uri.queryParameters;
  } on FormatException {
    return const AbrirNuevo();
  }

  String? nombre(String clave) {
    final texto = quitarAcentosSueltos(parametros[clave] ?? '').trim();
    return texto.isEmpty ? null : texto;
  }

  final textoImporte = (parametros['importe'] ?? '').trim();
  final importe = leerImporteEnlace(textoImporte);

  return AbrirNuevo(
    categoria: nombre('categoria'),
    importe: importe,
    importeNoValido: textoImporte.isNotEmpty && importe == null,
    nota: _leerNota(parametros['nota']),
    cuenta: nombre('cuenta'),
  );
}

/// Importe de un enlace en céntimos, sin pasar por double: "12.50",
/// "12,5" y "12" valen; con más de 2 decimales, separador de miles,
/// signo, cero o cualquier otra cosa, null.
int? leerImporteEnlace(String texto) {
  final partes = RegExp(r'^(\d{1,9})(?:[.,](\d{1,2}))?$')
      .firstMatch(texto.trim());
  if (partes == null) return null;
  final euros = int.parse(partes[1]!);
  final centimos = int.parse((partes[2] ?? '0').padRight(2, '0'));
  final total = euros * 100 + centimos;
  return total > 0 ? total : null;
}

/// La nota recortada y, si es muy larga, cortada a [largoMaximoNota]
/// caracteres (sin partir un emoji por la mitad).
String? _leerNota(String? texto) {
  final nota = String.fromCharCodes(
    (texto ?? '').trim().runes.take(largoMaximoNota),
  ).trim();
  return nota.isEmpty ? null : nota;
}

/// Ruta interna a la que llevar un enlace, o null si [uri] no es un
/// enlace tino:// (entonces no hay nada que cambiar).
///
/// [actual] es la ruta que se está viendo. Si ya es la calculadora, el
/// enlace no la toca, para no perder lo que estuvieras escribiendo, y se
/// devuelve la misma ruta. La única excepción: si es la de apuntar uno
/// nuevo y está vacía ([calculadoraVacia], sin importe escrito), se
/// sustituye por la que pide el enlace.
String? rutaParaEnlace(
  Uri uri, {
  required Uri? actual,
  bool calculadoraVacia = false,
}) {
  final accion = interpretarEnlace(uri);
  if (accion == null) return null;
  if (actual != null && _calculadoraOcupada(accion, actual, calculadoraVacia)) {
    return actual.toString();
  }
  switch (accion) {
    case EnlaceDesconocido():
      return '/';
    case AbrirNuevo(
      :final categoria,
      :final importe,
      :final importeNoValido,
      :final nota,
      :final cuenta,
    ):
      // /nuevo cuelga de '/', así que debajo queda la principal: al
      // guardar o cerrar se vuelve a ella. Dentro de la app el importe va
      // en céntimos ("centimos=1250") para no volver a interpretarlo.
      final parametros = {
        'categoria': ?categoria,
        if (importe != null) 'centimos': '$importe',
        if (importeNoValido) 'importeNoValido': '1',
        'nota': ?nota,
        'cuenta': ?cuenta,
      };
      return Uri(
        path: '/nuevo',
        queryParameters: parametros.isEmpty ? null : parametros,
      ).toString();
  }
}

/// Aviso breve que enseñar cuando un enlace no se abre porque ya estás
/// apuntando otro movimiento, o null si el enlace sí se abre (o no hay
/// nada que avisar).
String? avisoEnlaceIgnorado(
  Uri uri, {
  required Uri? actual,
  bool calculadoraVacia = false,
}) {
  final accion = interpretarEnlace(uri);
  if (accion is! AbrirNuevo || actual == null) return null;
  if (!_calculadoraOcupada(accion, actual, calculadoraVacia)) return null;
  const base = 'Termina o cierra el movimiento abierto';
  if (accion.importe case final importe?) {
    return '$base para apuntar el pago de ${formatearImporte(importe)}';
  }
  if (accion.nota case final nota?) {
    return '$base para apuntar el pago en $nota';
  }
  return '$base antes de apuntar otro';
}

/// La calculadora está abierta y el enlace no debe tocarla: o estás
/// editando uno, o lo que hay escrito no se puede perder.
bool _calculadoraOcupada(
  AccionEnlace accion,
  Uri actual,
  bool calculadoraVacia,
) {
  if (!esCalculadora(actual)) return false;
  final sustituible =
      accion is AbrirNuevo && actual.path == '/nuevo' && calculadoraVacia;
  return !sustituible;
}

/// La calculadora está abierta: apuntando uno nuevo (/nuevo) o editando
/// uno (/movimiento/12).
bool esCalculadora(Uri ruta) =>
    ruta.path == '/nuevo' || ruta.path.startsWith('/movimiento/');
