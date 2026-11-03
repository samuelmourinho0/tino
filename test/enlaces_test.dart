import 'package:flutter_test/flutter_test.dart';
import 'package:tino/core/enlaces.dart';

void main() {
  AccionEnlace? leer(String url) => interpretarEnlace(Uri.parse(url));

  group('interpretarEnlace', () {
    test('las tres formas de tino://nuevo valen igual', () {
      expect(leer('tino://nuevo'), const AbrirNuevo());
      expect(leer('tino://nuevo/'), const AbrirNuevo());
      expect(leer('tino:///nuevo'), const AbrirNuevo());
      // Lo que llega a go_router: el path vacío ya cambiado por "/".
      expect(
        interpretarEnlace(Uri.parse('tino://nuevo').replace(path: '/')),
        const AbrirNuevo(),
      );
      expect(leer('TINO://Nuevo'), const AbrirNuevo());
    });

    test('con categoría, codificada o no', () {
      expect(
        leer('tino://nuevo?categoria=Ocio'),
        const AbrirNuevo(categoria: 'Ocio'),
      );
      expect(
        leer('tino://nuevo/?categoria=Comida%2FS%C3%BAper'),
        const AbrirNuevo(categoria: 'Comida/Súper'),
      );
      expect(
        leer('tino:///nuevo?categoria=Comida/Súper'),
        const AbrirNuevo(categoria: 'Comida/Súper'),
      );
      // "+" y %20 son espacios; los de los lados sobran.
      expect(
        leer('tino://nuevo?categoria=Otros+ingresos'),
        const AbrirNuevo(categoria: 'Otros ingresos'),
      );
      expect(
        leer('tino://nuevo?categoria=%20Ocio%20'),
        const AbrirNuevo(categoria: 'Ocio'),
      );
    });

    test('mayúsculas y tildes se conservan (la calculadora las ignora)', () {
      expect(
        leer('tino://nuevo?categoria=OCIO'),
        const AbrirNuevo(categoria: 'OCIO'),
      );
      expect(
        leer('tino://nuevo?categoria=comida/super'),
        const AbrirNuevo(categoria: 'comida/super'),
      );
      // "ú" escrita como "u" + acento suelto (U+0301): se queda en "u".
      expect(
        leer('tino://nuevo?categoria=Comida%2FSu%CC%81per'),
        const AbrirNuevo(categoria: 'Comida/Super'),
      );
    });

    test('parámetro vacío o ausente: sin categoría', () {
      expect(leer('tino://nuevo?categoria='), const AbrirNuevo());
      expect(leer('tino://nuevo?categoria=%20%20'), const AbrirNuevo());
      expect(leer('tino://nuevo?otra=cosa'), const AbrirNuevo());
    });

    test('desconocidas y rutas internas', () {
      expect(leer('tino://'), const EnlaceDesconocido());
      expect(leer('tino://ajustes'), const EnlaceDesconocido());
      expect(leer('tino://nuevo/gasto'), const EnlaceDesconocido());
      expect(leer('tino:///'), const EnlaceDesconocido());
      // No son enlaces tino://: el router no los toca.
      expect(leer('/nuevo?categoria=Ocio'), isNull);
      expect(leer('/'), isNull);
      expect(leer('https://nuevo'), isNull);
    });
  });

  group('rutaParaEnlace', () {
    String? ruta(String url, {String? actual}) => rutaParaEnlace(
      Uri.parse(url),
      actual: actual == null ? null : Uri.parse(actual),
    );

    test('a la calculadora, encima de la principal', () {
      expect(ruta('tino://nuevo', actual: '/'), '/nuevo');
      expect(
        ruta('tino://nuevo?categoria=Comida/Súper', actual: '/movimientos'),
        '/nuevo?categoria=Comida%2FS%C3%BAper',
      );
      // Al arrancar en frío aún no hay ruta actual.
      expect(ruta('tino://nuevo?categoria=Ocio'), '/nuevo?categoria=Ocio');
    });

    test('si la calculadora ya está abierta, se queda como está', () {
      expect(
        ruta('tino://nuevo?categoria=Ocio', actual: '/nuevo?tipo=ingreso'),
        '/nuevo?tipo=ingreso',
      );
      expect(ruta('tino://nuevo', actual: '/movimiento/12'), '/movimiento/12');
      // Tampoco la cierra un enlace desconocido.
      expect(ruta('tino://ajustes', actual: '/nuevo'), '/nuevo');
    });

    test('desconocida → principal; ruta interna → sin cambios', () {
      expect(ruta('tino://ajustes', actual: '/estadisticas'), '/');
      expect(ruta('/estadisticas', actual: '/'), isNull);
    });
  });
}
