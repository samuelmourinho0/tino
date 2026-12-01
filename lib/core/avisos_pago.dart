import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Permiso de notificaciones de TINO en iOS.
enum PermisoAvisos {
  /// Aún no se ha preguntado.
  sinDecidir,
  activado,
  denegado,

  /// No hay código nativo que responda (tests, o un fallo raro).
  noDisponible,
}

/// Un aviso de Apple Pay que se ha tocado: su identificador (único por
/// pago) y el enlace tino://nuevo… que abre.
typedef AvisoTocado = ({String id, String url});

/// Comunicación con el código Swift de los avisos de Apple Pay
/// (ios/Runner/AppDelegate.swift) por el canal "tino/avisos".
///
/// Un MethodChannel es como una llamada a una función que está al otro
/// lado (en Swift): se le pasa el nombre del método y unos argumentos, y
/// devuelve un Future con la respuesta. Swift también puede llamar a Dart
/// por el mismo canal ("abrirAviso", al tocar un aviso con la app abierta).
abstract final class AvisosPago {
  static const canal = MethodChannel('tino/avisos');

  static Future<PermisoAvisos> estadoPermiso() => _permiso('estadoPermiso');

  /// Pide el permiso (iOS solo enseña la pregunta la primera vez) y
  /// devuelve cómo queda.
  static Future<PermisoAvisos> pedirPermiso() => _permiso('pedirPermiso');

  /// Abre los ajustes de notificaciones de TINO en la app Ajustes.
  static Future<void> abrirAjustes() => _llamar<void>('abrirAjustes');

  /// Programa un aviso de ejemplo a los 5 segundos. False si no se pudo
  /// (por ejemplo, sin permiso).
  static Future<bool> probarAviso() async =>
      await _llamar<bool>('probarAviso') ?? false;

  /// El aviso que se tocó con la app cerrada, si lo hay. Swift lo entrega
  /// una sola vez: después de pedirlo ya no lo tiene.
  static Future<AvisoTocado?> obtenerPendiente() async =>
      leerAviso(await _llamar<Object?>('obtenerPendiente'));

  /// Convierte lo que manda Swift ({"id": …, "url": …}) en un
  /// [AvisoTocado], o null si no tiene esa forma.
  static AvisoTocado? leerAviso(Object? datos) {
    if (datos is! Map) return null;
    final id = datos['id'];
    final url = datos['url'];
    if (id is! String || url is! String || url.isEmpty) return null;
    return (id: id, url: url);
  }

  static Future<PermisoAvisos> _permiso(String metodo) async =>
      switch (await _llamar<String>(metodo)) {
        'sinDecidir' => PermisoAvisos.sinDecidir,
        'activado' => PermisoAvisos.activado,
        'denegado' => PermisoAvisos.denegado,
        _ => PermisoAvisos.noDisponible,
      };

  /// Llama a Swift sin que un fallo rompa nada: sin código nativo (en los
  /// tests) o con un error, devuelve null.
  static Future<T?> _llamar<T>(String metodo) async {
    try {
      return await canal.invokeMethod<T>(metodo);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (error) {
      debugPrint('Avisos de Apple Pay: $metodo falló: $error');
      return null;
    }
  }
}
