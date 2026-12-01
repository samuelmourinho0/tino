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

  group('importe, nota y cuenta (avisos de Apple Pay)', () {
    test('importe con punto, coma o sin decimales, en céntimos', () {
      expect(
        leer('tino://nuevo?importe=12.50'),
        const AbrirNuevo(importe: 1250),
      );
      expect(
        leer('tino://nuevo?importe=12,5'),
        const AbrirNuevo(importe: 1250),
      );
      expect(leer('tino://nuevo?importe=12'), const AbrirNuevo(importe: 1200));
      expect(leer('tino://nuevo?importe=0.05'), const AbrirNuevo(importe: 5));
      expect(
        leer('tino://nuevo?importe=%2012.50%20'),
        const AbrirNuevo(importe: 1250),
      );
      expect(
        leer('tino://nuevo?importe=1234.56'),
        const AbrirNuevo(importe: 123456),
      );
    });

    test('importe no válido: se ignora y se avisa', () {
      for (final importe in [
        '12.345', // 3 decimales
        '-12.50',
        '0',
        '0.00',
        'abc',
        '12,50%E2%82%AC', // "12,50€"
        '1.234,56', // separador de miles
        '12.',
        '.50',
      ]) {
        expect(
          leer('tino://nuevo?importe=$importe'),
          const AbrirNuevo(importeNoValido: true),
          reason: importe,
        );
      }
      // Vacío es como si no viniera: sin aviso.
      expect(leer('tino://nuevo?importe='), const AbrirNuevo());
    });

    test('leerImporteEnlace no pasa por double', () {
      expect(leerImporteEnlace('0.29'), 29);
      expect(leerImporteEnlace('1.10'), 110);
      expect(leerImporteEnlace('999999999.99'), 99999999999);
      expect(leerImporteEnlace('1000000000'), isNull);
    });

    test('nota codificada y sin codificar, con tildes y con "&"', () {
      expect(
        leer('tino://nuevo?nota=Mercadona'),
        const AbrirNuevo(nota: 'Mercadona'),
      );
      expect(
        leer('tino://nuevo?nota=Caf%C3%A9%20Bar'),
        const AbrirNuevo(nota: 'Café Bar'),
      );
      expect(
        leer('tino://nuevo?nota=Café Bar'),
        const AbrirNuevo(nota: 'Café Bar'),
      );
      expect(
        leer('tino://nuevo?nota=Ben%20%26%20Jerry%27s'),
        const AbrirNuevo(nota: "Ben & Jerry's"),
      );
      // Un "&" sin codificar separa parámetros: la nota se corta ahí.
      expect(
        leer('tino://nuevo?nota=Ben&Jerry'),
        const AbrirNuevo(nota: 'Ben'),
      );
      // "+" es un espacio; "%2B" es un "+".
      expect(
        leer('tino://nuevo?nota=a+b%2B1'),
        const AbrirNuevo(nota: 'a b+1'),
      );
      expect(leer('tino://nuevo?nota=%20%20'), const AbrirNuevo());
    });

    test('nota muy larga: se corta a lo que admite la calculadora', () {
      final larga = 'x' * 200;
      final accion = leer('tino://nuevo?nota=$larga') as AbrirNuevo;
      expect(accion.nota, 'x' * largoMaximoNota);
      // Sin partir un emoji por la mitad.
      final emojis = '😀' * 200;
      final conEmojis = leer(
        'tino://nuevo?nota=${Uri.encodeQueryComponent(emojis)}',
      ) as AbrirNuevo;
      expect(conEmojis.nota, '😀' * largoMaximoNota);
    });

    test('cuenta: se conserva como viene (la calculadora la busca)', () {
      expect(
        leer('tino://nuevo?cuenta=ABANCA'),
        const AbrirNuevo(cuenta: 'ABANCA'),
      );
      expect(
        leer('tino://nuevo?cuenta=%20revolut%20'),
        const AbrirNuevo(cuenta: 'revolut'),
      );
      expect(leer('tino://nuevo?cuenta='), const AbrirNuevo());
    });

    test('todo junto y con categoría', () {
      expect(
        leer(
          'tino://nuevo?importe=12.50&nota=Mercadona&cuenta=ABANCA'
          '&categoria=Comida%2FS%C3%BAper',
        ),
        const AbrirNuevo(
          categoria: 'Comida/Súper',
          importe: 1250,
          nota: 'Mercadona',
          cuenta: 'ABANCA',
        ),
      );
    });

    test('codificación rota: calculadora vacía', () {
      expect(leer('tino://nuevo?nota=%E9'), const AbrirNuevo());
    });
  });

  group('rutaParaEnlace con importe, nota y cuenta', () {
    test('importe en céntimos dentro de la app', () {
      expect(
        rutaParaEnlace(
          Uri.parse('tino://nuevo?importe=12.50&nota=Mercadona&cuenta=ABANCA'),
          actual: Uri.parse('/'),
        ),
        '/nuevo?centimos=1250&nota=Mercadona&cuenta=ABANCA',
      );
      expect(
        rutaParaEnlace(
          Uri.parse('tino://nuevo?importe=-3&categoria=Ocio'),
          actual: null,
        ),
        '/nuevo?categoria=Ocio&importeNoValido=1',
      );
    });

    test('calculadora vacía: se sustituye; con algo escrito, no', () {
      final enlace = Uri.parse('tino://nuevo?importe=12.50&nota=Mercadona');
      final nuevo = Uri.parse('/nuevo?tipo=ingreso');
      expect(
        rutaParaEnlace(enlace, actual: nuevo, calculadoraVacia: true),
        '/nuevo?centimos=1250&nota=Mercadona',
      );
      expect(
        avisoEnlaceIgnorado(enlace, actual: nuevo, calculadoraVacia: true),
        isNull,
      );

      expect(rutaParaEnlace(enlace, actual: nuevo), '/nuevo?tipo=ingreso');
      expect(
        avisoEnlaceIgnorado(enlace, actual: nuevo),
        'Termina o cierra el movimiento abierto para apuntar el pago de '
        '12,50\u00A0€',
      );

      // Editando, nunca se sustituye (aunque se diga que está vacía).
      final editar = Uri.parse('/movimiento/12');
      expect(
        rutaParaEnlace(enlace, actual: editar, calculadoraVacia: true),
        '/movimiento/12',
      );
      // Un enlace desconocido tampoco cierra una calculadora vacía.
      expect(
        rutaParaEnlace(
          Uri.parse('tino://ajustes'),
          actual: Uri.parse('/nuevo'),
          calculadoraVacia: true,
        ),
        '/nuevo',
      );
    });

    test('aviso según lo que trae el enlace', () {
      final abierta = Uri.parse('/nuevo');
      String? aviso(String url) =>
          avisoEnlaceIgnorado(Uri.parse(url), actual: abierta);
      expect(
        aviso('tino://nuevo?nota=Mercadona'),
        'Termina o cierra el movimiento abierto para apuntar el pago en '
        'Mercadona',
      );
      expect(
        aviso('tino://nuevo'),
        'Termina o cierra el movimiento abierto antes de apuntar otro',
      );
      expect(aviso('tino://ajustes'), isNull);
      expect(
        avisoEnlaceIgnorado(Uri.parse('tino://nuevo'), actual: Uri.parse('/')),
        isNull,
      );
    });
  });
}
