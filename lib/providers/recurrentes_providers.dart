import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/movimiento_detalle.dart';
import '../data/models/recurrente_detalle.dart';
import '../data/repositories/recurrentes_repository.dart';
import 'datos_providers.dart';

final recurrentesRepositoryProvider = Provider(
  (ref) => RecurrentesRepository(ref.watch(baseDatosProvider)),
);

/// Se completa cuando ha terminado la primera generación de recurrentes
/// tras abrir la app (bien o mal). Lo que deba esperar a que la base de
/// datos esté lista y los recurrentes al día, como abrir un aviso de Apple
/// Pay tocado con la app cerrada, espera a `.future`.
final primeraGeneracionProvider = Provider<Completer<void>>(
  (ref) => Completer<void>(),
);

final recurrentesProvider = StreamProvider<List<RecurrenteDetalle>>(
  (ref) => ref.watch(recurrentesRepositoryProvider).observar(),
);

final _idsPorRevisarProvider = StreamProvider<List<int>>(
  (ref) => ref.watch(recurrentesRepositoryProvider).observarPorRevisar(),
);

/// Movimientos que los recurrentes han apuntado solos y que aún no has
/// visto. Si borras alguno, desaparece de aquí.
final porRevisarProvider = StreamProvider<List<MovimientoDetalle>>((ref) {
  final ids = ref.watch(_idsPorRevisarProvider).value ?? const <int>[];
  if (ids.isEmpty) return Stream.value(const []);
  return ref.watch(movimientosRepositoryProvider).observarPorIds(ids);
});
