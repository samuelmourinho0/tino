import '../../core/utils/dinero.dart';
import '../../core/utils/texto.dart';
import 'movimiento_detalle.dart';

/// Filtra movimientos por un texto de búsqueda.
///
/// Busca en la nota, la categoría, las cuentas y el importe. Si se escriben
/// varias palabras tienen que aparecer todas ("mercadona 12" encuentra la
/// compra de 12,40 € en Mercadona). No distingue mayúsculas ni tildes.
List<MovimientoDetalle> filtrarMovimientos(
  List<MovimientoDetalle> movimientos,
  String consulta,
) {
  final terminos = normalizarTexto(consulta)
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  if (terminos.isEmpty) return movimientos;

  return movimientos.where((m) {
    final texto = _textoBuscable(m);
    return terminos.every(texto.contains);
  }).toList();
}

/// Todo el texto en el que se busca, junto y normalizado.
String _textoBuscable(MovimientoDetalle m) {
  final importe = formatearImporte(m.importe); // "1.234,56 €"
  return normalizarTexto(
    [
      m.movimiento.nota,
      m.categoria?.nombre ?? 'transferencia',
      m.cuenta.nombre,
      m.cuentaDestino?.nombre ?? '',
      importe,
      importe.replaceAll('.', ''), // también "1234,56"
    ].join(' '),
  );
}
