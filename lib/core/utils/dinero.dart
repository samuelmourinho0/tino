/// Utilidades para mostrar dinero.
///
/// En TINO todos los importes son **céntimos enteros** (`int`). Así evitamos
/// los errores de redondeo de `double` (en double, 0.1 + 0.2 da
/// 0.30000000000000004). Solo al mostrarlos se convierten a texto.
library;

/// Signo menos tipográfico (−), más elegante que el guion (-) en importes.
const signoMenos = '−';

/// Formatea céntimos con el formato español: `123456` → `1.234,56 €`.
///
/// No usamos `NumberFormat.currency` de intl porque en es_ES la norma CLDR
/// no agrupa los miles en números de cuatro cifras (daría `1234,56 €`).
String formatearImporte(
  int centimos, {
  String simbolo = '€',
  bool conSigno = false,
}) {
  final valorAbsoluto = centimos.abs();
  final euros = agruparMiles((valorAbsoluto ~/ 100).toString());
  final decimales = (valorAbsoluto % 100).toString().padLeft(2, '0');

  final signo = centimos < 0
      ? signoMenos
      : (conSigno && centimos > 0 ? '+' : '');
  //   es un espacio que no se parte: el € nunca se queda solo en
  // otra línea.
  return '$signo$euros,$decimales $simbolo';
}

/// Inserta puntos cada tres cifras: `"1234567"` → `"1.234.567"`.
String agruparMiles(String digitos) {
  final buffer = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digitos[i]);
  }
  return buffer.toString();
}
