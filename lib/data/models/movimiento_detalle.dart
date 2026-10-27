import '../database/app_database.dart';

/// Un movimiento junto con su categoría y sus cuentas, ya cruzados en la
/// consulta (JOIN) para no tener que buscarlos uno a uno al pintar.
class MovimientoDetalle {
  const MovimientoDetalle({
    required this.movimiento,
    required this.cuenta,
    this.categoria,
    this.cuentaDestino,
  });

  final Movimiento movimiento;
  final Cuenta cuenta;

  /// Nula en las transferencias.
  final Categoria? categoria;

  /// Solo en las transferencias.
  final Cuenta? cuentaDestino;

  TipoMovimiento get tipo => movimiento.tipo;
  int get importe => movimiento.importe;

  /// Importe con signo según cómo afecta al saldo: gasto negativo, ingreso
  /// positivo y transferencia 0 (el dinero no sale de tus cuentas).
  int get efectoEnSaldo => switch (tipo) {
    TipoMovimiento.gasto => -importe,
    TipoMovimiento.ingreso => importe,
    TipoMovimiento.transferencia => 0,
  };
}
