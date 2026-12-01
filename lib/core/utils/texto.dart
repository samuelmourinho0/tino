/// Pasa a minúsculas y quita tildes, para comparar sin que importen:
/// "Nómina" y "nomina" se consideran iguales.
String normalizarTexto(String texto) {
  const conTilde = 'áàäâéèëêíìïîóòöôúùüûñç';
  const sinTilde = 'aaaaeeeeiiiioooouuuunc';
  final buffer = StringBuffer();
  for (final letra in texto.trim().toLowerCase().split('')) {
    final i = conTilde.indexOf(letra);
    buffer.write(i == -1 ? letra : sinTilde[i]);
  }
  return buffer.toString();
}

/// Quita los acentos "sueltos" (marcas combinadas, U+0300-U+036F). Algunas
/// apps escriben "ú" como "u" + "´" en dos caracteres; así "Súper" se
/// queda en "Super" y las búsquedas sin tildes lo encuentran igual.
String quitarAcentosSueltos(String texto) =>
    texto.replaceAll(RegExp(r'[̀-ͯ]'), '');

/// Para comparar notas: sin mayúsculas, sin tildes (también las sueltas) y
/// sin espacios a los lados. "Mercadona " y "MERCADONA" son la misma.
String normalizarNota(String nota) =>
    normalizarTexto(quitarAcentosSueltos(nota));
