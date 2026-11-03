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
  /// positivo.
  ///
  /// Una transferencia, mirada desde [cuentaId] (la del filtro), suma si
  /// llega a esa cuenta y resta si sale de ella. Sin filtro (todas las
  /// cuentas) vale 0: el dinero sale de una cuenta tuya y entra en otra.
  int efectoEnSaldo({int? cuentaId}) => switch (tipo) {
    TipoMovimiento.gasto => -importe,
    TipoMovimiento.ingreso => importe,
    TipoMovimiento.transferencia => llegaA(cuentaId) - saleDe(cuentaId),
  };

  /// Lo que una transferencia mete en [cuentaId] (0 si no va a ella). Si
  /// las cuentas tienen distinta divisa, lo que llega en la de destino,
  /// como en el saldo de cada cuenta.
  int llegaA(int? cuentaId) =>
      tipo == TipoMovimiento.transferencia &&
          cuentaId != null &&
          movimiento.cuentaDestinoId == cuentaId
      ? movimiento.importeDestino ?? importe
      : 0;

  /// Lo que una transferencia saca de [cuentaId] (0 si no sale de ella).
  int saleDe(int? cuentaId) =>
      tipo == TipoMovimiento.transferencia &&
          cuentaId != null &&
          movimiento.cuentaId == cuentaId
      ? importe
      : 0;
}
