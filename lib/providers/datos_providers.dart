import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../data/repositories/ajustes_repository.dart';
import '../data/repositories/categorias_repository.dart';
import '../data/repositories/cuentas_repository.dart';
import '../data/repositories/movimientos_repository.dart';

// Providers de acceso a datos.
//
// Un provider es una "caja" global que Riverpod crea la primera vez que
// alguien la lee y que avisa a quien la escuche (ref.watch) cuando cambia.
// Las pantallas nunca crean la base de datos ni los repositorios: los piden
// aquí. En los tests se puede sustituir la base de datos real por una en
// memoria con `baseDatosProvider.overrideWithValue(...)`.

final baseDatosProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final movimientosRepositoryProvider = Provider(
  (ref) => MovimientosRepository(ref.watch(baseDatosProvider)),
);

final cuentasRepositoryProvider = Provider(
  (ref) => CuentasRepository(ref.watch(baseDatosProvider)),
);

final categoriasRepositoryProvider = Provider(
  (ref) => CategoriasRepository(ref.watch(baseDatosProvider)),
);

final ajustesRepositoryProvider = Provider(
  (ref) => AjustesRepository(ref.watch(baseDatosProvider)),
);

/// Cuentas activas. StreamProvider convierte el Stream de drift en un
/// AsyncValue (cargando / datos / error) que los widgets pueden escuchar.
final cuentasProvider = StreamProvider<List<Cuenta>>(
  (ref) => ref.watch(cuentasRepositoryProvider).observarActivas(),
);

final cuentasArchivadasProvider = StreamProvider<List<Cuenta>>(
  (ref) => ref.watch(cuentasRepositoryProvider).observarArchivadas(),
);

final categoriasArchivadasProvider = StreamProvider<List<Categoria>>(
  (ref) => ref.watch(categoriasRepositoryProvider).observarArchivadas(),
);

/// Saldo actual de cada cuenta (id → céntimos).
final saldosCuentasProvider = StreamProvider<Map<int, int>>(
  (ref) => ref.watch(cuentasRepositoryProvider).observarSaldos(),
);

/// Todas las categorías activas (de gasto y de ingreso).
final categoriasProvider = StreamProvider<List<Categoria>>(
  (ref) => ref.watch(categoriasRepositoryProvider).observarActivas(),
);

/// Categorías activas de un tipo. Un "family" es un provider con parámetro.
final categoriasDeTipoProvider =
    Provider.family<List<Categoria>, TipoCategoria>((ref, tipo) {
      final todas = ref.watch(categoriasProvider).value ?? const [];
      return [
        for (final c in todas)
          if (c.tipo == tipo) c,
      ];
    });

/// Id de la última cuenta usada al apuntar (o null si aún no hay).
final ultimaCuentaIdProvider = StreamProvider<int?>(
  (ref) => ref
      .watch(ajustesRepositoryProvider)
      .observar(ClavesAjustes.ultimaCuenta)
      .map((valor) => valor == null ? null : int.tryParse(valor)),
);
