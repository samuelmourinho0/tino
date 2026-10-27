import '../../core/utils/fechas.dart';
import '../database/app_database.dart';
import 'movimiento_detalle.dart';

/// Totales de un periodo, calculados a partir de sus movimientos.
///
/// Se calcula en Dart (no en SQL) porque un periodo tiene como mucho unos
/// cientos de movimientos y así el código es más fácil de seguir.
class ResumenPeriodo {
  const ResumenPeriodo._({
    required this.movimientos,
    required this.ingresos,
    required this.gastos,
    required this.gastoPorCategoria,
  });

  factory ResumenPeriodo.calcular(List<MovimientoDetalle> movimientos) {
    var ingresos = 0;
    var gastos = 0;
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
          // Mover dinero entre tus cuentas no es ni gasto ni ingreso.
          break;
      }
    }

    return ResumenPeriodo._(
      movimientos: movimientos,
      ingresos: ingresos,
      gastos: gastos,
      gastoPorCategoria: gastoPorCategoria,
    );
  }

  /// Ordenados del más reciente al más antiguo.
  final List<MovimientoDetalle> movimientos;
  final int ingresos;
  final int gastos;

  /// id de categoría → céntimos gastados en el periodo.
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
  int total = 0;
}

/// Agrupa por categoría: primero gastos, luego ingresos y al final las
/// transferencias. Dentro de cada tipo, de mayor a menor importe.
List<GrupoCategoria> agruparPorCategoria(List<MovimientoDetalle> movimientos) {
  final grupos = <String, GrupoCategoria>{};
  for (final m in movimientos) {
    final clave = '${m.tipo.name}-${m.categoria?.id}';
    final grupo = grupos.putIfAbsent(
      clave,
      () => GrupoCategoria(m.tipo, m.categoria),
    );
    grupo.movimientos.add(m);
    grupo.total += m.importe;
  }
  return grupos.values.toList()..sort((a, b) {
    final porTipo = a.tipo.index.compareTo(b.tipo.index);
    return porTipo != 0 ? porTipo : b.total.compareTo(a.total);
  });
}

/// Movimientos de un mismo día.
class GrupoDia {
  GrupoDia(this.dia);

  final DateTime dia;
  final List<MovimientoDetalle> movimientos = [];

  /// Ingresos menos gastos del día.
  int get neto => movimientos.fold(0, (suma, m) => suma + m.efectoEnSaldo);
}

/// Agrupa por día manteniendo el orden (del más reciente al más antiguo).
List<GrupoDia> agruparPorDia(List<MovimientoDetalle> movimientos) {
  final grupos = <GrupoDia>[];
  for (final m in movimientos) {
    final dia = soloDia(m.movimiento.fecha);
    if (grupos.isEmpty || grupos.last.dia != dia) grupos.add(GrupoDia(dia));
    grupos.last.movimientos.add(m);
  }
  return grupos;
}
