import '../../core/utils/fechas.dart';
import '../database/app_database.dart';
import 'movimiento_detalle.dart';

/// Totales de un periodo, calculados a partir de sus movimientos.
///
/// Se calcula en Dart (no en SQL) porque un periodo tiene como mucho unos
/// cientos de movimientos y así el código es más fácil de seguir.
///
/// Las transferencias dependen de [cuentaId] (la cuenta del filtro):
/// - Todas las cuentas: no son ni gasto ni ingreso (el dinero sale de una
///   cuenta tuya y entra en otra; se anulan).
/// - Una cuenta: lo que le llega suma a [ingresos] y lo que sale de ella,
///   a [gastos]. Así el saldo es lo que de verdad ha cambiado esa cuenta.
class ResumenPeriodo {
  const ResumenPeriodo._({
    required this.movimientos,
    required this.cuentaId,
    required this.ingresos,
    required this.gastos,
    required this.transferenciasEntrantes,
    required this.transferenciasSalientes,
    required this.gastoPorCategoria,
  });

  /// [movimientos] son los del periodo, ya filtrados por [cuentaId] (como
  /// los da `observarEnRango`).
  factory ResumenPeriodo.calcular(
    List<MovimientoDetalle> movimientos, {
    int? cuentaId,
  }) {
    var ingresos = 0;
    var gastos = 0;
    var entrantes = 0;
    var salientes = 0;
    final gastoPorCategoria = <int, int>{};

    for (final m in movimientos) {
      switch (m.tipo) {
        case TipoMovimiento.gasto:
          gastos += m.importe;
          final id = m.movimiento.categoriaId;
          if (id != null) {
            gastoPorCategoria[id] = (gastoPorCategoria[id] ?? 0) + m.importe;
          }
        case TipoMovimiento.ingreso:
          ingresos += m.importe;
        case TipoMovimiento.transferencia:
          // Sin cuenta (todas) las dos valen 0.
          entrantes += m.llegaA(cuentaId);
          salientes += m.saleDe(cuentaId);
      }
    }

    return ResumenPeriodo._(
      movimientos: movimientos,
      cuentaId: cuentaId,
      ingresos: ingresos + entrantes,
      gastos: gastos + salientes,
      transferenciasEntrantes: entrantes,
      transferenciasSalientes: salientes,
      gastoPorCategoria: gastoPorCategoria,
    );
  }

  /// Ordenados del más reciente al más antiguo.
  final List<MovimientoDetalle> movimientos;

  /// Cuenta desde la que se mira (null = todas).
  final int? cuentaId;

  /// Con una cuenta, incluyen las transferencias que le llegan.
  final int ingresos;

  /// Con una cuenta, incluyen las transferencias que salen de ella.
  final int gastos;

  /// La parte de [ingresos] que son transferencias (0 con todas las cuentas).
  final int transferenciasEntrantes;

  /// La parte de [gastos] que son transferencias (0 con todas las cuentas).
  final int transferenciasSalientes;

  /// id de categoría → céntimos gastados en el periodo. Solo gastos de
  /// verdad: las transferencias no tienen categoría.
  final Map<int, int> gastoPorCategoria;

  int get saldo => ingresos - gastos;
  bool get estaVacio => movimientos.isEmpty;
}

/// Movimientos de una misma categoría (o todas las transferencias juntas).
class GrupoCategoria {
  GrupoCategoria(this.tipo, this.categoria);

  final TipoMovimiento tipo;

  /// Nula en el grupo de transferencias.
  final Categoria? categoria;
  final List<MovimientoDetalle> movimientos = [];

  /// Suma de los importes, sin signo.
  int total = 0;

  /// Cómo cambia el saldo (con signo): negativo en los gastos, positivo en
  /// los ingresos y, en las transferencias, lo que entra menos lo que sale
  /// de la cuenta filtrada (0 con todas las cuentas).
  int neto = 0;
}

/// Agrupa por categoría: primero gastos, luego ingresos y al final las
/// transferencias. Dentro de cada tipo, de mayor a menor importe.
///
/// [cuentaId] es la cuenta desde la que se mira (para el neto de las
/// transferencias).
List<GrupoCategoria> agruparPorCategoria(
  List<MovimientoDetalle> movimientos, {
  int? cuentaId,
}) {
  final grupos = <String, GrupoCategoria>{};
  for (final m in movimientos) {
    final clave = '${m.tipo.name}-${m.categoria?.id}';
    final grupo = grupos.putIfAbsent(
      clave,
      () => GrupoCategoria(m.tipo, m.categoria),
    );
    grupo.movimientos.add(m);
    grupo.total += m.importe;
    grupo.neto += m.efectoEnSaldo(cuentaId: cuentaId);
  }
  return grupos.values.toList()..sort((a, b) {
    final porTipo = a.tipo.index.compareTo(b.tipo.index);
    return porTipo != 0 ? porTipo : b.total.compareTo(a.total);
  });
}

/// Movimientos de un mismo día.
class GrupoDia {
  GrupoDia(this.dia, {this.cuentaId});

  final DateTime dia;

  /// Cuenta desde la que se mira (null = todas).
  final int? cuentaId;
  final List<MovimientoDetalle> movimientos = [];

  /// Ingresos menos gastos del día (con una cuenta, también lo que le
  /// llega y sale por transferencias).
  int get neto => movimientos.fold(
    0,
    (suma, m) => suma + m.efectoEnSaldo(cuentaId: cuentaId),
  );
}

/// Agrupa por día manteniendo el orden (del más reciente al más antiguo).
List<GrupoDia> agruparPorDia(
  List<MovimientoDetalle> movimientos, {
  int? cuentaId,
}) {
  final grupos = <GrupoDia>[];
  for (final m in movimientos) {
    final dia = soloDia(m.movimiento.fecha);
    if (grupos.isEmpty || grupos.last.dia != dia) {
      grupos.add(GrupoDia(dia, cuentaId: cuentaId));
    }
    grupos.last.movimientos.add(m);
  }
  return grupos;
}
