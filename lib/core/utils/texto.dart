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
