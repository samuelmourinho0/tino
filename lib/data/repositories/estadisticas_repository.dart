import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../models/estadisticas.dart';

/// Consultas de la pantalla de estadísticas.
///
/// Todas suman en SQL (SUM … GROUP BY), así a la app solo llegan unos
/// pocos números aunque haya miles de movimientos. Devuelven Streams:
/// si apuntas, editas o borras un movimiento, drift repite la consulta y
/// las estadísticas se actualizan solas.
///
/// Reglas comunes:
/// - Las transferencias no son ni gasto ni ingreso: nunca entran.
/// - Con [cuentaId], solo los movimientos de esa cuenta.
/// - Las categorías archivadas cuentan igual que las demás.
class EstadisticasRepository {
  EstadisticasRepository(this._db);

  final AppDatabase _db;

  $MovimientosTable get _m => _db.movimientos;

  /// Condiciones de fecha y cuenta, comunes a todas las consultas.
  Expression<bool> _filtro({
    DateTime? desde,
    DateTime? hasta,
    int? cuentaId,
    bool soloGastos = false,
  }) {
    final m = _m;
    return [
      soloGastos
          ? m.tipo.equalsValue(TipoMovimiento.gasto)
          : m.tipo.isInValues([TipoMovimiento.gasto, TipoMovimiento.ingreso]),
      if (desde != null) m.fecha.isBiggerOrEqualValue(desde),
      if (hasta != null) m.fecha.isSmallerThanValue(hasta),
      if (cuentaId != null) m.cuentaId.equals(cuentaId),
    ].reduce((a, b) => a & b);
  }

  /// Gastos e ingresos entre [desde] (incluido) y [hasta] (excluido). Sin
  /// fechas, de siempre.
  Stream<Totales> observarTotales({
    DateTime? desde,
    DateTime? hasta,
    int? cuentaId,
  }) {
    final m = _m;
    final total = m.importe.sum();
    final consulta = _db.selectOnly(m)
      ..addColumns([m.tipo, total])
      ..where(_filtro(desde: desde, hasta: hasta, cuentaId: cuentaId))
      ..groupBy([m.tipo]);
    return consulta.watch().map((filas) {
      var gastos = 0;
      var ingresos = 0;
      for (final fila in filas) {
        final importe = fila.read(total) ?? 0;
        switch (fila.readWithConverter(m.tipo)) {
          case TipoMovimiento.gasto:
            gastos = importe;
          case TipoMovimiento.ingreso:
            ingresos = importe;
          case _:
            break;
        }
      }
      return Totales(gastos: gastos, ingresos: ingresos);
    });
  }

  /// Gasto por categoría, de mayor a menor. Incluye las archivadas.
  Stream<List<GastoCategoria>> observarGastoPorCategoria({
    DateTime? desde,
    DateTime? hasta,
    int? cuentaId,
  }) {
    final m = _m;
    final c = _db.categorias;
    final total = m.importe.sum();
    // Se parte de las categorías (todas sus columnas, para el nombre, el
    // icono…) y se unen sus movimientos sin traer sus columnas: de ellos
    // solo interesa la suma.
    final consulta =
        _db.select(c).join([
            innerJoin(m, m.categoriaId.equalsExp(c.id), useColumns: false),
          ])
          ..addColumns([total])
          ..where(
            _filtro(
              desde: desde,
              hasta: hasta,
              cuentaId: cuentaId,
              soloGastos: true,
            ),
          )
          ..groupBy([c.id])
          ..orderBy([OrderingTerm.desc(total), OrderingTerm.asc(c.orden)]);
    return consulta.watch().map(
      (filas) => [
        for (final fila in filas)
          GastoCategoria(fila.readTable(c), fila.read(total) ?? 0),
      ],
    );
  }

  /// Día de cada movimiento en hora local, como texto: "2026-11-02".
  ///
  /// drift guarda las fechas en segundos desde 1970 (UTC); 'localtime' las
  /// pasa a la hora del iPhone, con su cambio de hora, igual que Dart.
  Expression<String> _diaLocal(String formato) => CustomExpression<String>(
    "strftime('$formato', \"movimientos\".\"fecha\", 'unixepoch', 'localtime')",
  );

  /// Gastos e ingresos de cada mes entre [desde] y [hasta]. Las claves son
  /// el día 1 de cada mes.
  Stream<Map<DateTime, Totales>> observarPorMes({
    required DateTime desde,
    required DateTime hasta,
    int? cuentaId,
  }) {
    final m = _m;
    final mes = _diaLocal('%Y-%m');
    final total = m.importe.sum();
    final consulta = _db.selectOnly(m)
      ..addColumns([mes, m.tipo, total])
      ..where(_filtro(desde: desde, hasta: hasta, cuentaId: cuentaId))
      ..groupBy([mes, m.tipo]);
    return consulta.watch().map((filas) {
      final porMes = <DateTime, Totales>{};
      for (final fila in filas) {
        final partes = fila.read(mes)!.split('-');
        final clave = DateTime(int.parse(partes[0]), int.parse(partes[1]));
        final previo = porMes[clave] ?? Totales.cero;
        final importe = fila.read(total) ?? 0;
        porMes[clave] = fila.readWithConverter(m.tipo) == TipoMovimiento.gasto
            ? Totales(gastos: importe, ingresos: previo.ingresos)
            : Totales(gastos: previo.gastos, ingresos: importe);
      }
      return porMes;
    });
  }

  /// Gasto de cada día entre [desde] y [hasta] (para el gráfico pequeño).
  Stream<Map<DateTime, int>> observarGastoPorDia({
    required DateTime desde,
    required DateTime hasta,
    int? cuentaId,
  }) {
    final m = _m;
    final dia = _diaLocal('%Y-%m-%d');
    final total = m.importe.sum();
    final consulta = _db.selectOnly(m)
      ..addColumns([dia, total])
      ..where(
        _filtro(
          desde: desde,
          hasta: hasta,
          cuentaId: cuentaId,
          soloGastos: true,
        ),
      )
      ..groupBy([dia]);
    return consulta.watch().map(
      (filas) => {
        for (final fila in filas)
          DateTime.parse(fila.read(dia)!): fila.read(total) ?? 0,
      },
    );
  }

  /// Fecha del primer movimiento (de cualquier tipo, también
  /// transferencias: marca cuándo empezaste a usar la app o esa cuenta).
  Stream<DateTime?> observarPrimerMovimiento({int? cuentaId}) {
    final m = _m;
    final primero = m.fecha.min();
    final consulta = _db.selectOnly(m)..addColumns([primero]);
    if (cuentaId != null) {
      consulta.where(
        m.cuentaId.equals(cuentaId) | m.cuentaDestinoId.equals(cuentaId),
      );
    }
    return consulta.watchSingle().map((fila) => fila.read(primero));
  }
}
