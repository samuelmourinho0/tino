import 'package:drift/drift.dart';

import '../../core/utils/fechas.dart';
import '../database/app_database.dart';
import '../models/recurrente_detalle.dart';
import '../models/repeticion.dart';
import 'ajustes_repository.dart';

/// Movimientos recurrentes: las plantillas y el generador que apunta las
/// repeticiones cuando llega su día.
class RecurrentesRepository {
  RecurrentesRepository(this._db) : _ajustes = AjustesRepository(_db);

  final AppDatabase _db;
  final AjustesRepository _ajustes;

  /// Tope de repeticiones que se apuntan de golpe por recurrente (por si
  /// uno diario lleva meses sin abrirse la app).
  static const _maximoPorRecurrente = 400;

  /// Todos los recurrentes, del más próximo al más lejano.
  Stream<List<RecurrenteDetalle>> observar() {
    final r = _db.recurrentes;
    final destino = _db.alias(_db.cuentas, 'destino');
    final consulta =
        _db.select(r).join([
          innerJoin(_db.cuentas, _db.cuentas.id.equalsExp(r.cuentaId)),
          leftOuterJoin(
            _db.categorias,
            _db.categorias.id.equalsExp(r.categoriaId),
          ),
          leftOuterJoin(destino, destino.id.equalsExp(r.cuentaDestinoId)),
        ])..orderBy([
          OrderingTerm(expression: r.proximaFecha),
          OrderingTerm(expression: r.id),
        ]);

    return consulta.watch().map(
      (filas) => [
        for (final fila in filas)
          RecurrenteDetalle(
            recurrente: fila.readTable(r),
            cuenta: fila.readTable(_db.cuentas),
            categoria: fila.readTableOrNull(_db.categorias),
            cuentaDestino: fila.readTableOrNull(destino),
          ),
      ],
    );
  }

  Future<Recurrente?> obtener(int id) => (_db.select(
    _db.recurrentes,
  )..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<int> crear(RecurrentesCompanion recurrente) =>
      _db.into(_db.recurrentes).insert(recurrente);

  Future<void> guardar(Recurrente recurrente) =>
      _db.update(_db.recurrentes).replace(recurrente);

  /// Los movimientos que ya apuntó se quedan (pierden el enlace).
  Future<void> borrar(int id) =>
      (_db.delete(_db.recurrentes)..where((r) => r.id.equals(id))).go();

  /// Para "Saltar la próxima" y su "Deshacer".
  Future<void> cambiarProximaFecha(int id, DateTime fecha) =>
      (_db.update(_db.recurrentes)..where((r) => r.id.equals(id))).write(
        RecurrentesCompanion(proximaFecha: Value(soloDia(fecha))),
      );

  /// Apunta [movimiento] y crea a la vez el recurrente que lo repetirá
  /// (el "Repetir" de la pantalla de añadir). Devuelve el id del
  /// movimiento.
  Future<int> apuntarYRepetir(
    MovimientosCompanion movimiento,
    Repeticion repeticion,
  ) => _db.transaction(() async {
    final dia = soloDia(movimiento.fecha.value);
    final recurrenteId = await crear(
      RecurrentesCompanion.insert(
        tipo: movimiento.tipo.value,
        importe: movimiento.importe.value,
        cuentaId: movimiento.cuentaId.value,
        cuentaDestinoId: movimiento.cuentaDestinoId,
        categoriaId: movimiento.categoriaId,
        nota: movimiento.nota,
        frecuencia: repeticion.frecuencia,
        intervalo: Value(repeticion.intervalo),
        fechaInicio: dia,
        // Este ya es el primero: el recurrente empieza por el siguiente.
        proximaFecha: repeticion.siguiente(dia, inicio: dia),
      ),
    );
    return _db
        .into(_db.movimientos)
        .insert(movimiento.copyWith(recurrenteId: Value(recurrenteId)));
  });

  /// Apunta todas las repeticiones que ya han llegado (hasta hoy
  /// incluido) y devuelve los ids de los movimientos creados.
  ///
  /// Si la app lleva días sin abrirse, se ponen al día todas las que
  /// falten, cada una con su fecha. Con [paraRevisar], los ids se guardan
  /// para enseñártelos al volver a la pantalla principal.
  ///
  /// Todo va en una transacción: si se llama dos veces a la vez, la
  /// segunda espera y ya no encuentra nada pendiente (nunca se duplican).
  Future<List<int>> generarPendientes({
    DateTime? ahora,
    bool paraRevisar = true,
  }) => _db.transaction(() async {
    final hoy = soloDia(ahora ?? DateTime.now());
    final manana = DateTime(hoy.year, hoy.month, hoy.day + 1);

    final debidos =
        await (_db.select(_db.recurrentes)..where(
              (r) =>
                  r.activo.equals(true) &
                  r.proximaFecha.isSmallerThanValue(manana),
            ))
            .get();

    // Todas las repeticiones pendientes de todos los recurrentes.
    final pendientes = <(DateTime, Recurrente)>[];
    for (final r in debidos) {
      var fecha = r.proximaFecha;
      var n = 0;
      while (fecha.isBefore(manana) &&
          (r.fechaFin == null || !fecha.isAfter(r.fechaFin!)) &&
          n++ < _maximoPorRecurrente) {
        pendientes.add((fecha, r));
        fecha = r.repeticion.siguiente(fecha, inicio: r.fechaInicio);
      }
      await cambiarProximaFecha(r.id, fecha);
    }

    // En orden de fecha y, el mismo día, primero ingresos, luego
    // transferencias y al final gastos: así "pasar 100 € al ahorro"
    // queda después de cobrar la nómina.
    const ordenTipo = {
      TipoMovimiento.ingreso: 0,
      TipoMovimiento.transferencia: 1,
      TipoMovimiento.gasto: 2,
    };
    pendientes.sort((a, b) {
      final porFecha = a.$1.compareTo(b.$1);
      if (porFecha != 0) return porFecha;
      final porTipo = ordenTipo[a.$2.tipo]!.compareTo(ordenTipo[b.$2.tipo]!);
      return porTipo != 0 ? porTipo : a.$2.id.compareTo(b.$2.id);
    });

    final ids = <int>[];
    for (final (fecha, r) in pendientes) {
      ids.add(
        await _db
            .into(_db.movimientos)
            .insert(
              MovimientosCompanion.insert(
                tipo: r.tipo,
                importe: r.importe,
                cuentaId: r.cuentaId,
                cuentaDestinoId: Value(r.cuentaDestinoId),
                importeDestino: Value(r.importeDestino),
                categoriaId: Value(r.categoriaId),
                fecha: fecha,
                nota: Value(r.nota),
                recurrenteId: Value(r.id),
              ),
            ),
      );
    }

    if (paraRevisar && ids.isNotEmpty) {
      final previos = _leerIds(
        await _ajustes.obtener(ClavesAjustes.recurrentesPorRevisar),
      );
      await _ajustes.guardar(
        ClavesAjustes.recurrentesPorRevisar,
        [...previos, ...ids].join(','),
      );
    }
    return ids;
  });

  /// Ids de los movimientos apuntados solos que aún no has revisado.
  Stream<List<int>> observarPorRevisar() =>
      _ajustes.observar(ClavesAjustes.recurrentesPorRevisar).map(_leerIds);

  Future<void> marcarRevisados() =>
      _ajustes.borrar(ClavesAjustes.recurrentesPorRevisar);

  static List<int> _leerIds(String? texto) => [
    for (final parte in (texto ?? '').split(',')) ?int.tryParse(parte),
  ];
}
