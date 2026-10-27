import 'package:drift/drift.dart';

import '../database/app_database.dart';

class CuentasRepository {
  CuentasRepository(this._db);

  final AppDatabase _db;

  /// Cuentas no archivadas, en el orden elegido por el usuario.
  Stream<List<Cuenta>> observarActivas() {
    final consulta = _db.select(_db.cuentas)
      ..where((c) => c.archivada.equals(false))
      ..orderBy([(c) => OrderingTerm(expression: c.orden)]);
    return consulta.watch();
  }

  Stream<List<Cuenta>> observarArchivadas() {
    final consulta = _db.select(_db.cuentas)
      ..where((c) => c.archivada.equals(true))
      ..orderBy([(c) => OrderingTerm(expression: c.nombre)]);
    return consulta.watch();
  }

  Future<Cuenta?> obtener(int id) => (_db.select(
    _db.cuentas,
  )..where((c) => c.id.equals(id))).getSingleOrNull();

  /// Crea la cuenta al final de la lista y devuelve su id.
  Future<int> crear(CuentasCompanion cuenta) async {
    return _db
        .into(_db.cuentas)
        .insert(cuenta.copyWith(orden: Value(await _siguienteOrden())));
  }

  Future<void> guardar(Cuenta cuenta) =>
      _db.update(_db.cuentas).replace(cuenta);

  /// Archivar no borra nada: la cuenta y sus movimientos siguen ahí, pero
  /// deja de aparecer en los selectores. Al recuperarla vuelve al final.
  Future<void> archivar(int id, {bool archivada = true}) async {
    await (_db.update(_db.cuentas)..where((c) => c.id.equals(id))).write(
      CuentasCompanion(
        archivada: Value(archivada),
        orden: archivada
            ? const Value.absent()
            : Value(await _siguienteOrden()),
      ),
    );
  }

  /// Guarda el orden nuevo: la cuenta en la posición i recibe orden = i.
  /// Va en una transacción para que nunca quede a medias.
  Future<void> reordenar(List<int> idsEnOrden) => _db.transaction(() async {
    for (final (i, id) in idsEnOrden.indexed) {
      await (_db.update(_db.cuentas)..where((c) => c.id.equals(id))).write(
        CuentasCompanion(orden: Value(i)),
      );
    }
  });

  Future<int> _siguienteOrden() async {
    final maximo = _db.cuentas.orden.max();
    final fila = await (_db.selectOnly(
      _db.cuentas,
    )..addColumns([maximo])).getSingle();
    return (fila.read(maximo) ?? -1) + 1;
  }

  /// Saldo actual de cada cuenta (id → céntimos).
  ///
  /// saldo = saldo inicial + ingresos − gastos − transferencias que salen
  ///         + transferencias que llegan
  ///
  /// Aquí SQL a mano es más claro que la API de drift. `readsFrom` le dice a
  /// drift qué tablas mirar para volver a emitir cuando cambien.
  Stream<Map<int, int>> observarSaldos() {
    return _db
        .customSelect(
          '''
          SELECT c.id AS id,
            c.saldo_inicial
            + COALESCE((
                SELECT SUM(CASE WHEN m.tipo = 'ingreso' THEN m.importe
                                ELSE -m.importe END)
                FROM movimientos m WHERE m.cuenta_id = c.id), 0)
            + COALESCE((
                SELECT SUM(COALESCE(m.importe_destino, m.importe))
                FROM movimientos m WHERE m.cuenta_destino_id = c.id), 0)
            AS saldo
          FROM cuentas c
          ''',
          readsFrom: {_db.cuentas, _db.movimientos},
        )
        .watch()
        .map(
          (filas) => {
            for (final fila in filas)
              fila.read<int>('id'): fila.read<int>('saldo'),
          },
        );
  }
}
