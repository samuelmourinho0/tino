import '../../core/utils/dinero.dart';
import '../database/app_database.dart';

/// Un presupuesto de categoría con las categorías que cubre.
class PresupuestoConCategorias {
  const PresupuestoConCategorias(this.presupuesto, this.categorias);

  final Presupuesto presupuesto;

  /// En el orden del anillo.
  final List<Categoria> categorias;

  /// "Comida/Súper" o, si agrupa varias, "Ropa + Otros".
  String get nombre => categorias.map((c) => c.nombre).join(' + ');
}

/// Cómo va un presupuesto: bien, aviso (80 % o más) o superado (más del
/// 100 %).
enum NivelPresupuesto { bien, aviso, superado }

/// Lo gastado en un mes frente al límite de un presupuesto.
class EstadoPresupuesto {
  const EstadoPresupuesto({
    required this.nombre,
    required this.limite,
    required this.gastado,
    this.presupuestoId,
    this.categorias = const [],
    this.esGlobal = false,
    this.esSuma = false,
  });

  /// "Global", "Ocio", "Ropa + Otros"…
  final String nombre;
  final int limite;
  final int gastado;

  /// Nulo en el global y en la suma de los de categoría.
  final int? presupuestoId;
  final List<Categoria> categorias;

  /// El presupuesto de todo el mes (no el de una categoría).
  final bool esGlobal;

  /// La suma de todos los de categoría (cuando no hay global).
  final bool esSuma;

  /// Lo que queda; negativo si te has pasado.
  int get restante => limite - gastado;

  /// 0,0 = nada gastado; 1,0 = justo el límite; más de 1 = pasado.
  double get proporcion => limite <= 0 ? 0 : gastado / limite;

  /// Porcentaje gastado, redondeado hacia abajo (79,9 % → 79).
  int get porcentaje => limite <= 0 ? 0 : gastado * 100 ~/ limite;

  /// Con enteros (céntimos × 100) para no tener errores de redondeo justo
  /// en el 80 %.
  NivelPresupuesto get nivel {
    if (gastado > limite) return NivelPresupuesto.superado;
    if (gastado * 100 >= limite * 80) return NivelPresupuesto.aviso;
    return NivelPresupuesto.bien;
  }
}

/// Todos los presupuestos de un mes ya calculados.
class ResumenPresupuestos {
  const ResumenPresupuestos._({
    required this.global,
    required this.categorias,
    required this.porCategoria,
  });

  /// [gastoPorCategoria]: céntimos gastados en el mes por cada categoría.
  factory ResumenPresupuestos.calcular({
    required int? limiteGlobal,
    required List<PresupuestoConCategorias> presupuestos,
    required Map<int, int> gastoPorCategoria,
  }) {
    int gastoEn(Iterable<Categoria> categorias) =>
        categorias.fold(0, (suma, c) => suma + (gastoPorCategoria[c.id] ?? 0));

    final estados = [
      for (final p in presupuestos)
        if (p.categorias.isNotEmpty)
          EstadoPresupuesto(
            nombre: p.nombre,
            limite: p.presupuesto.importe,
            gastado: gastoEn(p.categorias),
            presupuestoId: p.presupuesto.id,
            categorias: p.categorias,
          ),
    ];

    return ResumenPresupuestos._(
      global: limiteGlobal == null
          ? null
          : EstadoPresupuesto(
              nombre: 'Global',
              limite: limiteGlobal,
              gastado: gastoPorCategoria.values.fold(0, (a, b) => a + b),
              esGlobal: true,
            ),
      categorias: estados,
      porCategoria: {
        for (final e in estados)
          for (final c in e.categorias) c.id: e,
      },
    );
  }

  final EstadoPresupuesto? global;

  /// Presupuestos de categoría, en su orden.
  final List<EstadoPresupuesto> categorias;

  /// id de categoría → estado del presupuesto que la cubre.
  final Map<int, EstadoPresupuesto> porCategoria;

  bool get estaVacio => global == null && categorias.isEmpty;

  /// Lo que se muestra en el centro del anillo: el global o, si no hay,
  /// la suma de los presupuestos de categoría.
  EstadoPresupuesto? get total {
    if (global != null || categorias.isEmpty) return global;
    return EstadoPresupuesto(
      nombre: 'Presupuestos',
      limite: categorias.fold(0, (suma, e) => suma + e.limite),
      gastado: categorias.fold(0, (suma, e) => suma + e.gastado),
      esSuma: true,
    );
  }

  /// Suma de los límites de categoría (para avisar si supera al global).
  int get sumaCategorias => categorias.fold(0, (suma, e) => suma + e.limite);
}

/// Aviso que se muestra justo al apuntar un gasto que hace cruzar un
/// umbral (el 80 % o el 100 %).
class AvisoPresupuesto {
  const AvisoPresupuesto(this.estado);

  final EstadoPresupuesto estado;

  NivelPresupuesto get nivel => estado.nivel;

  String get texto {
    final global = estado.esGlobal;
    if (nivel == NivelPresupuesto.superado) {
      final donde = global ? 'del presupuesto del mes' : 'en ${estado.nombre}';
      return 'Te has pasado ${formatearImporte(-estado.restante)} $donde';
    }
    final de = global ? 'del presupuesto del mes' : 'de ${estado.nombre}';
    return 'Llevas el ${estado.porcentaje} % $de: '
        'quedan ${formatearImporte(estado.restante)}';
  }

  /// Compara los presupuestos de antes y después de apuntar un gasto en
  /// [categoriaId] y devuelve el aviso más grave que se haya cruzado
  /// ahora, o null si no ha cambiado de nivel ninguno.
  ///
  /// Solo avisa al cruzar: si ya estabas en el 85 % y apuntas otro gasto
  /// pequeño, no vuelve a avisar del 80 %.
  static AvisoPresupuesto? alApuntar({
    required ResumenPresupuestos antes,
    required ResumenPresupuestos despues,
    required int categoriaId,
  }) {
    // Primero el de la categoría: si los dos cruzan a la vez, es el más
    // concreto.
    final candidatos = [
      (antes.porCategoria[categoriaId], despues.porCategoria[categoriaId]),
      (antes.global, despues.global),
    ];
    AvisoPresupuesto? aviso;
    for (final (previo, nuevo) in candidatos) {
      if (nuevo == null || nuevo.nivel == NivelPresupuesto.bien) continue;
      final nivelPrevio = previo?.nivel ?? NivelPresupuesto.bien;
      if (nuevo.nivel.index <= nivelPrevio.index) continue;
      if (aviso == null || nuevo.nivel.index > aviso.nivel.index) {
        aviso = AvisoPresupuesto(nuevo);
      }
    }
    return aviso;
  }
}
