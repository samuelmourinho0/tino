import '../database/app_database.dart';

/// Un recurrente con su cuenta, su categoría y, si es una transferencia,
/// la cuenta destino.
class RecurrenteDetalle {
  const RecurrenteDetalle({
    required this.recurrente,
    required this.cuenta,
    this.cuentaDestino,
    this.categoria,
  });

  final Recurrente recurrente;
  final Cuenta cuenta;
  final Cuenta? cuentaDestino;
  final Categoria? categoria;

  TipoMovimiento get tipo => recurrente.tipo;

  /// Lo que lo identifica en las listas: la nota ("Spotify") o, si no
  /// tiene, la categoría ("Nómina") o las cuentas ("ABANCA → Ahorro").
  String get titulo {
    final nota = recurrente.nota.trim();
    if (nota.isNotEmpty) return nota;
    return categoria?.nombre ??
        '${cuenta.nombre} → ${cuentaDestino?.nombre ?? '?'}';
  }
}
