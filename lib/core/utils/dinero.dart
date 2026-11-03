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
  // \u00A0 es un espacio que no se parte: el € nunca se queda solo en
  // otra línea.
  return '$signo$euros,$decimales\u00A0$simbolo';
}

/// Euros enteros, para etiquetas pequeñas: 4580 → "45 €", −1230 → "−12 €".
///
/// Redondea hacia el cero: nunca dice que te queda más de lo que hay.
String formatearEurosEnteros(int centimos) {
  final euros = centimos ~/ 100;
  final signo = euros < 0 ? signoMenos : '';
  return '$signo${agruparMiles(euros.abs().toString())}\u00A0€';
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

/// Convierte lo que escribe el usuario en céntimos: "1.234,56" → 123456.
///
/// Acepta signo (− o -), "€" y espacios. Devuelve null si no es un importe.
/// La coma es el decimal. Si no hay coma, un punto seguido de 1 o 2 cifras
/// al final se toma como decimal ("12.5" → 12,50) y si no, como separador
/// de miles ("1.234" → 1.234,00).
int? parsearImporte(String texto) {
  var t = texto
      .replaceAll(RegExp('[\\s€\\u00A0]'), '')
      .replaceAll(signoMenos, '-');
  final negativo = t.startsWith('-');
  if (negativo || t.startsWith('+')) t = t.substring(1);

  if (t.contains(',')) {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'\.\d{1,2}$').hasMatch(t)) {
    // Quita los puntos de miles y deja solo el último (el decimal).
    t = t.replaceAll(RegExp(r'\.(?=.*\.)'), '');
  } else {
    t = t.replaceAll('.', '');
  }
  if (!RegExp(r'^\d{1,10}(\.\d{1,2})?$').hasMatch(t)) return null;

  final partes = t.split('.');
  final euros = int.parse(partes[0]);
  final centimos = partes.length > 1
      ? int.parse(partes[1].padRight(2, '0'))
      : 0;
  final total = euros * 100 + centimos;
  return negativo ? -total : total;
}

/// Importe sin el símbolo, para rellenar un campo de texto: "1.234,56".
String importeParaEditar(int centimos) =>
    formatearImporte(centimos).replaceAll('\u00A0€', '');
