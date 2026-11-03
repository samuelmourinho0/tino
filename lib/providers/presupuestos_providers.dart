import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/estado_presupuestos.dart';
import '../data/models/periodo.dart';
import '../data/repositories/ajustes_repository.dart';
import '../data/repositories/presupuestos_repository.dart';
import 'datos_providers.dart';
import 'periodo_providers.dart';

final presupuestosRepositoryProvider = Provider(
  (ref) => PresupuestosRepository(ref.watch(baseDatosProvider)),
);

/// Límite global del mes en céntimos, o null si no hay.
final presupuestoGlobalProvider = StreamProvider<int?>(
  (ref) => ref.watch(presupuestosRepositoryProvider).observarGlobal(),
);

/// Presupuestos de categoría con sus categorías.
final presupuestosProvider = StreamProvider<List<PresupuestoConCategorias>>(
  (ref) => ref.watch(presupuestosRepositoryProvider).observar(),
);

/// Gasto por categoría del mes que empieza en [mes] (el día 1).
///
/// `autoDispose`: al pasar de mes, la consulta del mes que ya no se ve se
/// cierra sola en vez de quedarse escuchando la base de datos.
final gastoDelMesProvider = StreamProvider.autoDispose
    .family<Map<int, int>, DateTime>(
      (ref, mes) => ref
          .watch(presupuestosRepositoryProvider)
          .observarGastoPorCategoria(mes, DateTime(mes.year, mes.month + 1)),
    );

/// Cómo van los presupuestos en el mes [mes], o null mientras cargan.
final resumenPresupuestosProvider = Provider.autoDispose
    .family<ResumenPresupuestos?, DateTime>((ref, mes) {
      final global = ref.watch(presupuestoGlobalProvider);
      final presupuestos = ref.watch(presupuestosProvider);
      final gasto = ref.watch(gastoDelMesProvider(mes));
      if (!global.hasValue || !presupuestos.hasValue || !gasto.hasValue) {
        return null;
      }
      return ResumenPresupuestos.calcular(
        limiteGlobal: global.value,
        presupuestos: presupuestos.value!,
        gastoPorCategoria: gasto.value!,
      );
    });

/// Si el modo presupuesto está encendido. Se guarda en Ajustes, así que la
/// app se abre como la dejaste.
final modoPresupuestoProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(ajustesRepositoryProvider)
      .observar(ClavesAjustes.modoPresupuesto)
      .map((valor) => valor == '1'),
);

/// Mes (día 1) que la pantalla principal muestra en modo presupuesto, o
/// null si no toca: el modo está apagado o no se está viendo un mes.
final mesPresupuestoProvider = Provider<DateTime?>((ref) {
  final activo = ref.watch(modoPresupuestoProvider).value ?? false;
  final periodo = ref.watch(periodoProvider);
  if (!activo || periodo.tipo != TipoPeriodo.mes) return null;
  return periodo.inicio;
});
