import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/calculadora_abierta.dart';
import '../../core/theme/colores_tino.dart';
import '../../core/utils/calculadora.dart';
import '../../core/utils/dinero.dart';
import '../../core/utils/fechas.dart';
import '../../core/utils/texto.dart';
import '../../core/constants/iconos.dart';
import '../../data/database/app_database.dart';
import '../../data/models/estado_presupuestos.dart';
import '../../data/models/repeticion.dart';
import '../../data/repositories/ajustes_repository.dart';
import '../../providers/datos_providers.dart';
import '../../providers/periodo_providers.dart';
import '../../providers/presupuestos_providers.dart';
import '../../providers/recurrentes_providers.dart';
import '../../widgets/icono_circular.dart';
import '../../widgets/progreso_presupuesto.dart';
import '../../widgets/pulsable.dart';
import '../../widgets/selectores.dart';
import '../inicio/widgets/botones_principales.dart';
import '../movimientos/widgets/acciones_movimiento.dart';
import 'widgets/cuentas_transferencia.dart';
import 'widgets/opciones_movimiento.dart';
import 'widgets/selector_tipo.dart';
import 'widgets/teclado_calculadora.dart';
import 'widgets/visor_importe.dart';

/// Lo que está elegido ahora mismo en la pantalla, ya resuelto contra la
/// base de datos (categoría y cuenta como objetos, no solo ids).
typedef _Seleccion = ({
  TipoMovimiento tipo,
  Categoria? categoria,
  Cuenta? cuenta,

  /// Solo en transferencias: la cuenta que recibe el dinero.
  Cuenta? destino,
});

/// Pantalla para apuntar un gasto, un ingreso o una transferencia entre
/// cuentas, y también para editar o duplicar uno existente (es el mismo
/// formulario, ya relleno).
///
/// Pensada para ir lo más rápido posible:
/// - Desde un icono de categoría: escribir importe → Guardar (1 toque).
/// - Desde "−"/"+": escribir importe → Elegir categoría → tocar categoría,
///   y se guarda directamente al elegirla.
///
/// El estado de la pantalla (lo tecleado, la fecha…) es local: vive en el
/// State con setState, porque no le interesa a ninguna otra pantalla. Lo
/// compartido (categorías, cuentas) se lee de Riverpod.
class NuevoMovimientoScreen extends ConsumerStatefulWidget {
  const NuevoMovimientoScreen({
    super.key,
    this.tipoInicial = TipoMovimiento.gasto,
    this.categoriaId,
    this.categoriaNombre,
    this.editarId,
    this.duplicarId,
    this.importeInicial,
    this.importeNoValido = false,
    this.notaInicial,
    this.cuentaNombre,
  });

  final TipoMovimiento tipoInicial;

  /// Categoría ya elegida (al tocar un icono del anillo).
  final int? categoriaId;

  /// Alternativa por nombre, para el enlace tino://nuevo?categoria=Ocio
  /// (fase 6). No distingue mayúsculas ni tildes. Si no existe (o está
  /// archivada) se avisa y se sigue sin categoría.
  final String? categoriaNombre;

  /// Movimiento que se edita (ruta /movimiento/:id).
  final int? editarId;

  /// Movimiento del que se hace una copia con fecha de hoy
  /// (ruta /nuevo?duplicar=id).
  final int? duplicarId;

  /// Importe ya escrito, en céntimos (enlace tino://nuevo?importe=12.50 o
  /// aviso de Apple Pay).
  final int? importeInicial;

  /// El enlace traía un importe que no vale: se abre sin importe y se
  /// avisa.
  final bool importeNoValido;

  /// Nota ya escrita (el comercio de un aviso de Apple Pay). Si no viene
  /// categoría, se propone la del último gasto con la misma nota.
  final String? notaInicial;

  /// Cuenta por nombre (enlace ?cuenta=ABANCA), con la misma regla que
  /// [categoriaNombre]. Si no existe o está archivada, se usa la cuenta de
  /// siempre y se avisa.
  final String? cuentaNombre;

  @override
  ConsumerState<NuevoMovimientoScreen> createState() =>
      _NuevoMovimientoScreenState();
}

class _NuevoMovimientoScreenState extends ConsumerState<NuevoMovimientoScreen> {
  final _calculadora = Calculadora();
  final _nota = TextEditingController();
  final _focoNota = FocusNode();

  /// Clave para poder llamar a `agitar()` del visor desde aquí.
  final _claveVisor = GlobalKey<VisorImporteState>();

  late TipoMovimiento _tipo = widget.tipoInicial;
  late int? _categoriaId = widget.categoriaId;
  late String? _categoriaNombre = widget.categoriaNombre;

  /// Cuenta elegida a mano. Si es null se usa la propuesta automática.
  int? _cuentaId;

  /// Cuenta destino de una transferencia elegida a mano.
  int? _cuentaDestinoId;
  DateTime _fecha = DateTime.now();

  /// Si se repite (se guarda además como recurrente). Solo al apuntar uno
  /// nuevo, no al editar.
  Repeticion? _repeticion;
  bool _guardando = false;

  /// El movimiento tal como estaba antes de editarlo (para "Deshacer").
  Movimiento? _original;

  /// Nombre de la categoría de un enlace que no se ha encontrado. Se
  /// enseña unos segundos en la píldora de la categoría.
  String? _categoriaNoEncontrada;
  Timer? _temporizadorAviso;

  /// Avisos del enlace (importe que no vale, cuenta que no existe): se
  /// enseñan juntos una sola vez, cuando ya se sabe si la cuenta existe.
  bool _avisosEnlaceMostrados = false;

  /// Lo que consulta el router para saber si puede sustituir esta
  /// calculadora por la de un enlace: solo si apuntas uno nuevo y aún no
  /// has escrito importe.
  bool _estaVacia() =>
      widget.editarId == null &&
      widget.duplicarId == null &&
      _calculadora.estaVacia;

  bool get _editando => widget.editarId != null;

  /// Solo al apuntar uno nuevo se vuelve a la pantalla principal, donde
  /// el aviso tiene que quedar por encima de los botones − / +.
  bool get _vuelveAInicio =>
      widget.editarId == null && widget.duplicarId == null;

  @override
  void initState() {
    super.initState();
    final id = widget.editarId ?? widget.duplicarId;
    if (id != null) _cargar(id);
    // Lo que trae un enlace o un aviso de Apple Pay. Nada se guarda hasta
    // que pulses Guardar.
    if (widget.importeInicial case final importe? when importe > 0) {
      _calculadora.cargar(importe);
    }
    if (widget.notaInicial case final nota?) _nota.text = nota;
    CalculadoraAbierta.registrar(_estaVacia);
    // En cuanto lleguen las categorías, se comprueba la del enlace.
    // fireImmediately: también si ya estaban cargadas.
    ref.listenManual(
      categoriasProvider,
      (_, categorias) => _comprobarCategoriaPorNombre(categorias.value),
      fireImmediately: true,
    );
    // El aviso del movimiento anterior ("Gasto de… · Deshacer") se pasaría
    // a esta pantalla y taparía el botón Guardar: se quita al entrar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    });
    // Cuenta del enlace, en cuanto lleguen las cuentas (va después del
    // hideCurrentSnackBar para que sus avisos no se borren nada más salir).
    ref.listenManual(
      cuentasProvider,
      (_, cuentas) => _comprobarCuentaPorNombre(cuentas.value),
      fireImmediately: true,
    );
    _sugerirCategoria();
  }

  /// Si el enlace trae una cuenta por nombre, la elige; si no hay ninguna
  /// activa con ese nombre, se queda la de siempre y se avisa. Después
  /// enseña los avisos del enlace.
  void _comprobarCuentaPorNombre(List<Cuenta>? cuentas) {
    if (cuentas == null || _avisosEnlaceMostrados) return;
    _avisosEnlaceMostrados = true;
    final avisos = [
      if (widget.importeNoValido) 'El importe del enlace no vale: escríbelo tú',
    ];
    if (widget.cuentaNombre case final nombre?) {
      final buscado = normalizarTexto(nombre);
      final cuenta = cuentas
          .where((c) => normalizarTexto(c.nombre) == buscado)
          .firstOrNull;
      if (cuenta == null) {
        avisos.add('No encuentro la cuenta «$nombre»');
      } else {
        _cuentaId ??= cuenta.id;
      }
    }
    // listenManual puede llamar aquí durante initState: se espera al final
    // del fotograma para repintar y enseñar el aviso.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {});
      if (avisos.isEmpty) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(persist: false, content: Text(avisos.join('\n'))),
        );
    });
  }

  /// Con una nota y sin categoría (un aviso de Apple Pay con el comercio),
  /// propone la categoría del último gasto con esa misma nota. Es solo una
  /// propuesta: se puede cambiar antes de guardar.
  Future<void> _sugerirCategoria() async {
    final nota = widget.notaInicial;
    if (nota == null ||
        widget.categoriaId != null ||
        widget.categoriaNombre != null ||
        widget.editarId != null ||
        widget.duplicarId != null) {
      return;
    }
    final id = await ref
        .read(movimientosRepositoryProvider)
        .categoriaSugeridaParaNota(nota);
    // Si mientras tanto ya has elegido algo (o cambiado a ingreso), manda
    // lo tuyo.
    if (id == null ||
        !mounted ||
        _categoriaId != null ||
        _categoriaNombre != null ||
        _tipo != TipoMovimiento.gasto) {
      return;
    }
    setState(() => _categoriaId = id);
  }

  /// Rellena el formulario con un movimiento guardado.
  Future<void> _cargar(int id) async {
    final m = await ref.read(movimientosRepositoryProvider).obtener(id);
    if (m == null || !mounted) return;
    setState(() {
      if (_editando) _original = m;
      _calculadora.cargar(m.importe);
      _tipo = m.tipo;
      _categoriaId = m.categoriaId;
      _categoriaNombre = null;
      _cuentaId = m.cuentaId;
      _cuentaDestinoId = m.cuentaDestinoId;
      // Al duplicar, la copia es de hoy; al editar se respeta la fecha.
      _fecha = _editando ? m.fecha : DateTime.now();
      _nota.text = m.nota;
    });
  }

  @override
  void dispose() {
    _temporizadorAviso?.cancel();
    CalculadoraAbierta.quitar(_estaVacia);
    _nota.dispose();
    _focoNota.dispose();
    super.dispose();
  }

  /// Si se abrió con un nombre de categoría (desde un enlace) y no hay
  /// ninguna activa con ese nombre, se olvida y se avisa unos segundos.
  /// Nunca falla: se puede seguir apuntando y elegir la categoría a mano.
  void _comprobarCategoriaPorNombre(List<Categoria>? categorias) {
    final nombre = _categoriaNombre;
    if (nombre == null || categorias == null) return;
    if (_buscarPorNombre(categorias, nombre) != null) return;
    // listenManual puede llamar aquí durante initState, donde no se puede
    // usar setState: se espera al final del fotograma.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _categoriaNombre != nombre) return;
      setState(() {
        _categoriaNombre = null;
        _categoriaNoEncontrada = nombre;
      });
      _temporizadorAviso?.cancel();
      _temporizadorAviso = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _categoriaNoEncontrada = null);
      });
    });
  }

  /// La categoría activa con ese nombre, sin importar mayúsculas ni
  /// tildes (la misma regla que hace únicos los nombres).
  static Categoria? _buscarPorNombre(
    List<Categoria> categorias,
    String nombre,
  ) {
    final buscado = normalizarTexto(nombre);
    return categorias
        .where((c) => normalizarTexto(c.nombre) == buscado)
        .firstOrNull;
  }

  // ---------------------------------------------------------------------
  // Resolver la selección
  // ---------------------------------------------------------------------

  _Seleccion _resolver({
    required List<Categoria> categorias,
    required List<Cuenta> cuentas,
    required int? cuentaFiltroId,
    required int? ultimaCuentaId,
  }) {
    // Las transferencias no tienen categoría. La elegida (si había) se
    // recuerda por si se vuelve a Gasto.
    Categoria? categoria;
    if (_tipo == TipoMovimiento.transferencia) {
      categoria = null;
    } else if (_categoriaId != null) {
      categoria = categorias.where((c) => c.id == _categoriaId).firstOrNull;
    } else if (_categoriaNombre != null) {
      categoria = _buscarPorNombre(categorias, _categoriaNombre!);
    }

    // Si hay categoría, el tipo lo marca ella (Nómina → ingreso).
    final tipo = switch (categoria?.tipo) {
      TipoCategoria.ingreso => TipoMovimiento.ingreso,
      TipoCategoria.gasto => TipoMovimiento.gasto,
      null => _tipo,
    };

    // Cuenta propuesta: la elegida a mano, la filtrada en la pantalla
    // principal, la última usada o la primera.
    Cuenta? buscarCuenta(int? id) =>
        id == null ? null : cuentas.where((c) => c.id == id).firstOrNull;
    final cuenta =
        buscarCuenta(_cuentaId) ??
        buscarCuenta(cuentaFiltroId) ??
        buscarCuenta(ultimaCuentaId) ??
        cuentas.firstOrNull;

    // Destino: el elegido (si no coincide con el origen) o la primera
    // cuenta distinta del origen.
    Cuenta? destino;
    if (tipo == TipoMovimiento.transferencia) {
      final elegido = buscarCuenta(_cuentaDestinoId);
      destino = elegido != null && elegido.id != cuenta?.id
          ? elegido
          : cuentas.where((c) => c.id != cuenta?.id).firstOrNull;
    }

    return (tipo: tipo, categoria: categoria, cuenta: cuenta, destino: destino);
  }

  /// Versión para usar dentro de callbacks (ref.read en vez de ref.watch).
  _Seleccion _seleccionActual() => _resolver(
    categorias: ref.read(categoriasProvider).value ?? const [],
    cuentas: ref.read(cuentasProvider).value ?? const [],
    cuentaFiltroId: ref.read(cuentaFiltroProvider),
    ultimaCuentaId: ref.read(ultimaCuentaIdProvider).value,
  );

  static TipoCategoria _tipoCategoria(TipoMovimiento tipo) =>
      tipo == TipoMovimiento.ingreso
      ? TipoCategoria.ingreso
      : TipoCategoria.gasto;

  // ---------------------------------------------------------------------
  // Acciones
  // ---------------------------------------------------------------------

  /// Ejecuta una acción de la calculadora y repinta.
  void _teclear(bool Function() accion) => setState(() => accion());

  void _cambiarTipo(TipoMovimiento nuevo) {
    final categoria = _seleccionActual().categoria;
    setState(() {
      _tipo = nuevo;
      // Una categoría de gasto no vale para un ingreso (ni al revés).
      if (nuevo != TipoMovimiento.transferencia &&
          categoria != null &&
          categoria.tipo != _tipoCategoria(nuevo)) {
        _categoriaId = null;
        _categoriaNombre = null;
      }
    });
  }

  Future<void> _elegirCategoria() async {
    final s = _seleccionActual();
    final elegida = await mostrarSelectorCategoria(
      context,
      tipo: _tipoCategoria(s.tipo),
      seleccionadaId: s.categoria?.id,
    );
    if (elegida == null) return;
    setState(() {
      _categoriaId = elegida.id;
      _categoriaNombre = null;
    });
  }

  /// Cuenta del gasto/ingreso, o cuenta de origen de una transferencia.
  Future<void> _elegirCuenta() async {
    final s = _seleccionActual();
    final elegida = await mostrarSelectorCuenta(
      context,
      seleccionadaId: s.cuenta?.id,
    );
    if (elegida == null) return;
    setState(() {
      // Si eliges como origen la que era el destino, se intercambian.
      if (elegida.id == s.destino?.id) _cuentaDestinoId = s.cuenta?.id;
      _cuentaId = elegida.id;
    });
  }

  Future<void> _elegirDestino() async {
    final s = _seleccionActual();
    final elegida = await mostrarSelectorCuenta(
      context,
      seleccionadaId: s.destino?.id,
    );
    if (elegida == null) return;
    setState(() {
      if (elegida.id == s.cuenta?.id) _cuentaId = s.destino?.id;
      _cuentaDestinoId = elegida.id;
    });
  }

  void _intercambiarCuentas() {
    final s = _seleccionActual();
    setState(() {
      _cuentaId = s.destino?.id;
      _cuentaDestinoId = s.cuenta?.id;
    });
  }

  Future<void> _elegirFecha() async {
    if (_editando) {
      final elegida = await mostrarSelectorFecha(context, _fecha);
      if (elegida != null) setState(() => _fecha = elegida);
      return;
    }
    final eleccion = await mostrarSelectorFechaYRepeticion(
      context,
      _fecha,
      _repeticion,
    );
    if (eleccion == null) return;
    setState(() {
      _fecha = eleccion.fecha;
      _repeticion = eleccion.repeticion;
    });
  }

  void _importeNoValido() {
    HapticFeedback.heavyImpact();
    _claveVisor.currentState?.agitar();
  }

  /// Botón principal: guarda o, si falta la categoría, la pide y guarda al
  /// elegirla.
  Future<void> _accionPrincipal() async {
    final importe = _calculadora.resultado;
    if (importe == null || importe <= 0) {
      _importeNoValido();
      return;
    }
    final s = _seleccionActual();
    if (s.tipo == TipoMovimiento.transferencia) {
      if (s.cuenta == null || s.destino == null) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            persist: false,
            content: Text('Para transferir necesitas al menos dos cuentas'),
          ),
        );
        return;
      }
      await _guardar(s, null, importe);
      return;
    }
    final categoria =
        s.categoria ??
        await mostrarSelectorCategoria(context, tipo: _tipoCategoria(s.tipo));
    if (categoria == null || !mounted) return;
    setState(() {
      _categoriaId = categoria.id;
      _categoriaNombre = null;
    });
    await _guardar(_seleccionActual(), categoria, importe);
  }

  /// [categoria] es null en las transferencias.
  Future<void> _guardar(_Seleccion s, Categoria? categoria, int importe) async {
    final cuenta = s.cuenta;
    if (cuenta == null || _guardando) return;
    _guardando = true;

    final movimientos = ref.read(movimientosRepositoryProvider);
    final ajustes = ref.read(ajustesRepositoryProvider);
    final presupuestos = ref.read(presupuestosRepositoryProvider);
    final recurrentes = ref.read(recurrentesRepositoryProvider);
    final repeticion = _editando ? null : _repeticion;
    final messenger = ScaffoldMessenger.of(context);
    // El aviso se muestra en la pantalla de debajo (el ScaffoldMessenger es
    // de toda la app). En la principal va por encima de los botones − / +
    // para no taparlos si quieres apuntar otro.
    final margenAviso = _vuelveAInicio
        ? EdgeInsets.fromLTRB(16, 0, 16, BotonesPrincipales.alto(context) + 16)
        : null;
    final original = _original;

    try {
      // Se guarda el día elegido con la hora actual (o la original al
      // editar), para que los movimientos de un mismo día queden ordenados.
      final hora = original?.fecha ?? DateTime.now();
      final fecha = DateTime(
        _fecha.year,
        _fecha.month,
        _fecha.day,
        hora.hour,
        hora.minute,
        hora.second,
      );

      // En una transferencia hay destino y no categoría; en el resto, al
      // revés. Al editar, esto también limpia lo que sobre si cambia el tipo.
      final destinoId = s.tipo == TipoMovimiento.transferencia
          ? s.destino?.id
          : null;

      // Cómo iban los presupuestos de ese mes antes de apuntar el gasto,
      // para avisar si ahora cruza el 80 % o el 100 %.
      final esGasto = s.tipo == TipoMovimiento.gasto && categoria != null;
      final antes = esGasto ? await presupuestos.resumenDelMes(fecha) : null;

      final String mensaje;
      final VoidCallback deshacer;
      if (original != null) {
        await movimientos.actualizar(
          original.copyWith(
            tipo: s.tipo,
            importe: importe,
            cuentaId: cuenta.id,
            cuentaDestinoId: Value(destinoId),
            categoriaId: Value(categoria?.id),
            fecha: fecha,
            nota: _nota.text.trim(),
          ),
        );
        mensaje = 'Cambios guardados';
        deshacer = () => movimientos.actualizar(original);
      } else {
        final nuevo = MovimientosCompanion.insert(
          tipo: s.tipo,
          importe: importe,
          cuentaId: cuenta.id,
          cuentaDestinoId: Value(destinoId),
          categoriaId: Value(categoria?.id),
          fecha: fecha,
          nota: Value(_nota.text.trim()),
        );
        // Con "Repetir", además se crea el recurrente (este es el primero).
        final id = repeticion == null
            ? await movimientos.insertar(nuevo)
            : await recurrentes.apuntarYRepetir(nuevo, repeticion);
        final cantidad = formatearImporte(importe);
        final repite = repeticion == null
            ? ''
            : ' · se repite ${repeticion.texto.toLowerCase()}';
        mensaje = switch (s.tipo) {
          TipoMovimiento.gasto =>
            'Gasto de $cantidad en ${categoria?.nombre}$repite',
          TipoMovimiento.ingreso =>
            'Ingreso de $cantidad en ${categoria?.nombre}$repite',
          TipoMovimiento.transferencia =>
            'Transferencia de $cantidad de ${cuenta.nombre} a '
                '${s.destino?.nombre}$repite',
        };
        // Deshacer quita el movimiento; el recurrente (si lo hay) también.
        deshacer = () async {
          final recurrenteId = (await movimientos.obtener(id))?.recurrenteId;
          await movimientos.borrar(id);
          if (repeticion != null && recurrenteId != null) {
            await recurrentes.borrar(recurrenteId);
          }
        };
      }
      final avisoPresupuesto = antes == null
          ? null
          : AvisoPresupuesto.alApuntar(
              antes: antes,
              despues: await presupuestos.resumenDelMes(fecha),
              categoriaId: categoria!.id,
            );
      await ajustes.guardar(ClavesAjustes.ultimaCuenta, '${cuenta.id}');
      // Un toque más fuerte si te avisa de un presupuesto.
      if (avisoPresupuesto == null) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.heavyImpact();
      }

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            persist: false,
            // Con aviso de presupuesto se deja más tiempo para leerlo.
            duration: Duration(seconds: avisoPresupuesto == null ? 4 : 6),
            margin: margenAviso,
            content: avisoPresupuesto == null
                ? Text(mensaje)
                : _ContenidoAviso(mensaje: mensaje, aviso: avisoPresupuesto),
            action: SnackBarAction(label: 'Deshacer', onPressed: deshacer),
          ),
        );
      if (mounted) context.pop();
    } catch (error) {
      _guardando = false;
      messenger.showSnackBar(
        SnackBar(persist: false, content: Text('No se pudo guardar: $error')),
      );
    }
  }

  /// Solo al editar: borra el movimiento y cierra la pantalla.
  Future<void> _borrar() async {
    final original = _original;
    if (original == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final repositorio = ref.read(movimientosRepositoryProvider);
    context.pop();
    await borrarConDeshacer(
      messenger: messenger,
      repositorio: repositorio,
      movimiento: original,
    );
  }

  /// Permite usar el teclado del Mac en el simulador (y un teclado
  /// Bluetooth en el iPhone).
  KeyEventResult _teclaFisica(KeyEvent evento) {
    if (_focoNota.hasFocus) return KeyEventResult.ignored;
    if (evento is! KeyDownEvent && evento is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final tecla = evento.logicalKey;
    if (tecla == LogicalKeyboardKey.backspace) {
      _teclear(_calculadora.borrar);
    } else if (tecla == LogicalKeyboardKey.enter ||
        tecla == LogicalKeyboardKey.numpadEnter) {
      _accionPrincipal();
    } else if (tecla == LogicalKeyboardKey.escape) {
      context.pop();
    } else {
      final caracter = evento.character ?? '';
      if (RegExp(r'^\d$').hasMatch(caracter)) {
        _teclear(() => _calculadora.digito(caracter));
      } else {
        final Operador? operador = switch (caracter) {
          '+' => Operador.sumar,
          '-' => Operador.restar,
          '*' || 'x' => Operador.multiplicar,
          '/' => Operador.dividir,
          _ => null,
        };
        if (operador != null) {
          _teclear(() => _calculadora.operador(operador));
        } else if (caracter == ',' || caracter == '.') {
          _teclear(_calculadora.coma);
        } else {
          return KeyEventResult.ignored;
        }
      }
    }
    return KeyEventResult.handled;
  }

  // ---------------------------------------------------------------------
  // Interfaz
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final s = _resolver(
      categorias: ref.watch(categoriasProvider).value ?? const [],
      cuentas: ref.watch(cuentasProvider).value ?? const [],
      cuentaFiltroId: ref.watch(cuentaFiltroProvider),
      ultimaCuentaId: ref.watch(ultimaCuentaIdProvider).value,
    );
    final esTransferencia = s.tipo == TipoMovimiento.transferencia;
    final colorTipo = switch (s.tipo) {
      TipoMovimiento.gasto => colores.gasto,
      TipoMovimiento.ingreso => colores.ingreso,
      TipoMovimiento.transferencia => colores.transferencia,
    };
    final cuenta = s.cuenta;

    return Focus(
      autofocus: true,
      onKeyEvent: (_, evento) => _teclaFisica(evento),
      child: Scaffold(
        // El teclado del sistema (al escribir la nota) se superpone en vez
        // de encoger la pantalla: así la calculadora nunca se aplasta.
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          minimum: const EdgeInsets.only(bottom: 8),
          child: LayoutBuilder(
            builder: (context, restricciones) {
              // Reparto del alto disponible. Las partes fijas miden lo
              // mínimo para tocarse bien (44 pt); el resto se reparte entre
              // el visor y el teclado.
              final alto = restricciones.maxHeight;
              const altoBarra = 52.0;
              const altoOpciones = 44.0;
              const separaciones = 8.0 + 12 + 10 + 10;
              final altoBoton = (alto * 0.075).clamp(50.0, 58.0);
              final libre = math.max(
                0.0,
                alto - altoBarra - altoOpciones - altoBoton - separaciones,
              );
              // Teclas de 88 pt como mucho, para que en los Pro Max no
              // queden gigantes.
              final altoTeclado = math.min(libre * 0.7, 4 * 88.0);
              final altoVisor = libre - altoTeclado;

              return Column(
                children: [
                  SizedBox(
                    height: altoBarra,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Cerrar',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => context.pop(),
                        ),
                        Expanded(
                          child: Center(
                            child: SelectorTipo(
                              tipo: s.tipo,
                              onCambiar: _cambiarTipo,
                            ),
                          ),
                        ),
                        if (_editando)
                          IconButton(
                            tooltip: 'Borrar',
                            icon: const Icon(Icons.delete_outline_rounded),
                            color: colores.gasto,
                            onPressed: _borrar,
                          )
                        else
                          const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: altoVisor,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Arriba: la categoría o, en una transferencia,
                          // las dos cuentas.
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: esTransferencia
                                ? CuentasTransferencia(
                                    origen: s.cuenta,
                                    destino: s.destino,
                                    onOrigen: _elegirCuenta,
                                    onDestino: _elegirDestino,
                                    onIntercambiar: _intercambiarCuentas,
                                  )
                                : _PildoraCategoria(
                                    categoria: s.categoria,
                                    aviso: _categoriaNoEncontrada == null
                                        ? null
                                        : 'No encuentro la categoría '
                                              '«$_categoriaNoEncontrada»',
                                    onTap: _elegirCategoria,
                                  ),
                          ),
                          Expanded(
                            child: VisorImporte(
                              key: _claveVisor,
                              expresion: _calculadora.texto,
                              resultado: _calculadora.resultado,
                              mostrarResultado: _calculadora.tieneOperacion,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: altoOpciones,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          // En transferencias las cuentas ya van arriba.
                          if (cuenta != null && !esTransferencia)
                            ChipOpcion(
                              icono: iconoDe(cuenta.icono),
                              colorIcono: Color(cuenta.color),
                              texto: cuenta.nombre,
                              etiqueta: 'Cuenta: ${cuenta.nombre}',
                              onTap: _elegirCuenta,
                            ),
                          const SizedBox(width: 8),
                          // Si se repite, el icono cambia (🔁) y se pinta
                          // del color de la app.
                          ChipOpcion(
                            icono: _repeticion == null
                                ? Icons.calendar_today_rounded
                                : Icons.event_repeat_rounded,
                            colorIcono: _repeticion == null
                                ? null
                                : Theme.of(context).colorScheme.primary,
                            texto: etiquetaDiaCorta(_fecha),
                            etiqueta: [
                              'Fecha: ${etiquetaDiaLarga(_fecha)}',
                              if (_repeticion case final r?)
                                'se repite ${r.texto.toLowerCase()}',
                            ].join(', '),
                            anchoMaximoTexto: 80,
                            onTap: _elegirFecha,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: CampoNota(
                              controller: _nota,
                              foco: _focoNota,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: altoTeclado,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TecladoCalculadora(
                        colorAcento: colorTipo,
                        onDigito: (d) => _teclear(() => _calculadora.digito(d)),
                        onComa: () => _teclear(_calculadora.coma),
                        onOperador: (op) =>
                            _teclear(() => _calculadora.operador(op)),
                        onBorrar: () => _teclear(_calculadora.borrar),
                        onLimpiar: () => _teclear(() {
                          _calculadora.limpiar();
                          return true;
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _BotonPrincipal(
                      alto: altoBoton,
                      color: colorTipo,
                      pideCategoria: !esTransferencia && s.categoria == null,
                      textoGuardar: _editando
                          ? 'Guardar cambios'
                          : (esTransferencia ? 'Transferir' : 'Guardar'),
                      onTap: _accionPrincipal,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Aviso tras guardar un gasto que cruza el 80 % o el 100 % de un
/// presupuesto: el mensaje normal y, debajo, el aviso con su icono.
class _ContenidoAviso extends StatelessWidget {
  const _ContenidoAviso({required this.mensaje, required this.aviso});

  final String mensaje;
  final AvisoPresupuesto aviso;

  @override
  Widget build(BuildContext context) {
    // La SnackBar tiene el fondo al revés que la app (oscuro en modo claro
    // y claro en modo oscuro), así que se usan los colores del otro modo.
    final paleta = Theme.of(context).brightness == Brightness.light
        ? ColoresTino.oscuro
        : ColoresTino.claro;
    final color = aviso.nivel == NivelPresupuesto.superado
        ? paleta.gasto
        : paleta.aviso;
    return Row(
      children: [
        Icon(iconoNivel(aviso.nivel), color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(mensaje),
              const SizedBox(height: 2),
              Text(
                aviso.texto,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Categoría elegida (o invitación a elegirla) encima del importe.
class _PildoraCategoria extends StatelessWidget {
  const _PildoraCategoria({
    required this.categoria,
    required this.onTap,
    this.aviso,
  });

  final Categoria? categoria;
  final VoidCallback onTap;

  /// "No encuentro la categoría «X»": se enseña en lugar de "Sin
  /// categoría" mientras no se elija ninguna.
  final String? aviso;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final c = categoria;
    final avisoVisible = c == null ? aviso : null;
    return Semantics(
      button: true,
      label: c != null
          ? 'Categoría: ${c.nombre}. Cambiar'
          : [?avisoVisible, 'Elegir categoría'].join('. '),
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Container(
            key: ValueKey(c?.id ?? avisoVisible),
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
            decoration: BoxDecoration(
              color: c != null
                  ? Color(c.color).withValues(alpha: 0.12)
                  : (avisoVisible != null
                        ? colores.aviso.withValues(alpha: 0.14)
                        : colores.tarjeta),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (c == null)
                  SizedBox.square(
                    dimension: 36,
                    child: Icon(
                      avisoVisible != null
                          ? Icons.warning_rounded
                          : Icons.grid_view_rounded,
                      size: 18,
                      color: avisoVisible != null
                          ? colores.aviso
                          : colores.textoSuave,
                    ),
                  )
                else
                  IconoCircular(
                    icono: c.icono,
                    color: Color(c.color),
                    tamano: 36,
                    relleno: true,
                  ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    c?.nombre ?? avisoVisible ?? 'Sin categoría',
                    // El aviso puede ocupar dos líneas (nombres largos).
                    maxLines: avisoVisible != null ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: c == null && avisoVisible == null
                          ? colores.textoSuave
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.expand_more_rounded,
                  size: 18,
                  color: colores.textoSuave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Guardar" (o "Transferir"); si falta la categoría, "Elegir categoría".
class _BotonPrincipal extends StatelessWidget {
  const _BotonPrincipal({
    required this.alto,
    required this.color,
    required this.pideCategoria,
    required this.textoGuardar,
    required this.onTap,
  });

  final double alto;
  final Color color;
  final bool pideCategoria;
  final String textoGuardar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Pulsable(
        escala: 0.97,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          height: alto,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Row(
              key: ValueKey(pideCategoria ? '' : textoGuardar),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  pideCategoria ? Icons.grid_view_rounded : Icons.check_rounded,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  pideCategoria ? 'Elegir categoría' : textoGuardar,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
