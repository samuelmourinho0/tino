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
/// - Con [cuentaId], solo los movimientos de esa cuenta.
/// - Las transferencias, en los totales (gastos, ingresos y balance):
///   - con todas las cuentas no cuentan (se anulan);
///   - con una cuenta, lo que sale de ella es gasto y lo que le llega,
///     ingreso (en [Totales] se ve qué parte es de transferencias).
/// - El gasto por categoría y por día no tiene transferencias nunca.
/// - Las categorías archivadas cuentan igual que las demás.
class EstadisticasRepository {
  EstadisticasRepository(this._db);

  final AppDatabase _db;

  $MovimientosTable get _m => _db.movimientos;

  /// Condiciones de fecha y cuenta de las consultas de solo gastos e
  /// ingresos (sin transferencias).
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
  /// fechas, de siempre. Con [cuentaId], también sus transferencias.
  Stream<Totales> observarTotales({
    DateTime? desde,
    DateTime? hasta,
    int? cuentaId,
  }) {
    final sumas = _SumasTotales(_m, cuentaId);
    final consulta = _db.selectOnly(_m)
      ..addColumns(sumas.columnas)
      ..where(_filtroTotales(desde: desde, hasta: hasta, cuentaId: cuentaId));
    return consulta.watchSingle().map(sumas.leer);
  }

  /// Movimientos que entran en los totales: gastos e ingresos y, con
  /// [cuentaId], también las transferencias que salen de esa cuenta o le
  /// llegan (en estas la cuenta puede ser la de destino).
  Expression<bool> _filtroTotales({
    DateTime? desde,
    DateTime? hasta,
    int? cuentaId,
  }) {
    final m = _m;
    return [
      if (cuentaId == null)
        m.tipo.isInValues([TipoMovimiento.gasto, TipoMovimiento.ingreso])
      else
        m.cuentaId.equals(cuentaId) | m.cuentaDestinoId.equals(cuentaId),
      if (desde != null) m.fecha.isBiggerOrEqualValue(desde),
      if (hasta != null) m.fecha.isSmallerThanValue(hasta),
    ].reduce((a, b) => a & b);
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

  /// Gastos e ingresos de cada mes entre [desde] y [hasta], con la misma
  /// regla que [observarTotales] (así cuadran con el resumen). Las claves
  /// son el día 1 de cada mes.
  Stream<Map<DateTime, Totales>> observarPorMes({
    required DateTime desde,
    required DateTime hasta,
    int? cuentaId,
  }) {
    final mes = _diaLocal('%Y-%m');
    final sumas = _SumasTotales(_m, cuentaId);
    final consulta = _db.selectOnly(_m)
      ..addColumns([mes, ...sumas.columnas])
      ..where(_filtroTotales(desde: desde, hasta: hasta, cuentaId: cuentaId))
      ..groupBy([mes]);
    return consulta.watch().map(
      (filas) => {
        for (final fila in filas)
          if (fila.read(mes)!.split('-') case [final a, final m])
            DateTime(int.parse(a), int.parse(m)): sumas.leer(fila),
      },
    );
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

/// Las cuatro sumas de [Totales] en una sola consulta, cada una con su
/// condición (`SUM(importe) FILTER (WHERE …)`).
class _SumasTotales {
  _SumasTotales($MovimientosTable m, int? cuentaId)
    : _gastos = m.importe.sum(filter: m.tipo.equalsValue(TipoMovimiento.gasto)),
      _ingresos = m.importe.sum(
        filter: m.tipo.equalsValue(TipoMovimiento.ingreso),
      ),
      _salen = m.importe.sum(
        filter:
            m.tipo.equalsValue(TipoMovimiento.transferencia) &
            (cuentaId == null
                ? const Constant(false)
                : m.cuentaId.equals(cuentaId)),
      ),
      // Lo que llega, en la divisa de destino (como el saldo de la cuenta).
      _entran = coalesce([m.importeDestino, m.importe]).sum(
        filter:
            m.tipo.equalsValue(TipoMovimiento.transferencia) &
            (cuentaId == null
                ? const Constant(false)
                : m.cuentaDestinoId.equals(cuentaId)),
      );

  final Expression<int> _gastos;
  final Expression<int> _ingresos;
  final Expression<int> _salen;
  final Expression<int> _entran;

  List<Expression<int>> get columnas => [_gastos, _ingresos, _salen, _entran];

  Totales leer(TypedResult fila) {
    final salen = fila.read(_salen) ?? 0;
    final entran = fila.read(_entran) ?? 0;
    return Totales(
      gastos: (fila.read(_gastos) ?? 0) + salen,
      ingresos: (fila.read(_ingresos) ?? 0) + entran,
      transferenciasSalientes: salen,
      transferenciasEntrantes: entran,
    );
  }
}
