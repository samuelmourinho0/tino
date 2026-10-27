import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colores_tino.dart';
import '../../core/utils/calculadora.dart';
import '../../core/utils/dinero.dart';
import '../../core/utils/fechas.dart';
import '../../core/utils/texto.dart';
import '../../core/constants/iconos.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/ajustes_repository.dart';
import '../../providers/datos_providers.dart';
import '../../providers/periodo_providers.dart';
import '../../widgets/icono_circular.dart';
import '../../widgets/pulsable.dart';
import '../inicio/widgets/botones_principales.dart';
import 'widgets/opciones_movimiento.dart';
import 'widgets/selector_tipo.dart';
import 'widgets/selectores.dart';
import 'widgets/teclado_calculadora.dart';
import 'widgets/visor_importe.dart';

/// Lo que está elegido ahora mismo en la pantalla, ya resuelto contra la
/// base de datos (categoría y cuenta como objetos, no solo ids).
typedef _Seleccion = ({
  TipoMovimiento tipo,
  Categoria? categoria,
  Cuenta? cuenta,
});

/// Pantalla para apuntar un gasto o un ingreso.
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
  });

  final TipoMovimiento tipoInicial;

  /// Categoría ya elegida (al tocar un icono del anillo).
  final int? categoriaId;

  /// Alternativa por nombre, para el enlace tino://nuevo?categoria=Ocio
  /// (fase 6). No distingue mayúsculas ni tildes.
  final String? categoriaNombre;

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
  DateTime _fecha = DateTime.now();
  bool _guardando = false;

  @override
  void dispose() {
    _nota.dispose();
    _focoNota.dispose();
    super.dispose();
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
    Categoria? categoria;
    if (_categoriaId != null) {
      categoria = categorias.where((c) => c.id == _categoriaId).firstOrNull;
    } else if (_categoriaNombre != null) {
      final buscado = normalizarTexto(_categoriaNombre!);
      categoria = categorias
          .where((c) => normalizarTexto(c.nombre) == buscado)
          .firstOrNull;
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

    return (tipo: tipo, categoria: categoria, cuenta: cuenta);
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
      if (categoria != null && categoria.tipo != _tipoCategoria(nuevo)) {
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

  Future<void> _elegirCuenta() async {
    final elegida = await mostrarSelectorCuenta(
      context,
      seleccionadaId: _seleccionActual().cuenta?.id,
    );
    if (elegida != null) setState(() => _cuentaId = elegida.id);
  }

  Future<void> _elegirFecha() async {
    final elegida = await mostrarSelectorFecha(context, _fecha);
    if (elegida != null) setState(() => _fecha = elegida);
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

  Future<void> _guardar(_Seleccion s, Categoria categoria, int importe) async {
    final cuenta = s.cuenta;
    if (cuenta == null || _guardando) return;
    _guardando = true;

    final movimientos = ref.read(movimientosRepositoryProvider);
    final ajustes = ref.read(ajustesRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final margenAviso = BotonesPrincipales.alto(context) + 16;

    try {
      // Se guarda el día elegido con la hora actual, para que los
      // movimientos de un mismo día queden ordenados.
      final ahora = DateTime.now();
      final id = await movimientos.insertar(
        MovimientosCompanion.insert(
          tipo: s.tipo,
          importe: importe,
          cuentaId: cuenta.id,
          categoriaId: Value(categoria.id),
          fecha: DateTime(
            _fecha.year,
            _fecha.month,
            _fecha.day,
            ahora.hour,
            ahora.minute,
            ahora.second,
          ),
          nota: Value(_nota.text.trim()),
        ),
      );
      await ajustes.guardar(ClavesAjustes.ultimaCuenta, '${cuenta.id}');
      HapticFeedback.mediumImpact();

      // El aviso se muestra en la pantalla principal (el ScaffoldMessenger
      // es de toda la app) y se coloca por encima de los botones − / +
      // para no taparlos si quieres apuntar otro.
      final queEs = s.tipo == TipoMovimiento.gasto ? 'Gasto' : 'Ingreso';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(seconds: 4),
            margin: EdgeInsets.fromLTRB(16, 0, 16, margenAviso),
            content: Text(
              '$queEs de ${formatearImporte(importe)} en ${categoria.nombre}',
            ),
            action: SnackBarAction(
              label: 'Deshacer',
              onPressed: () => movimientos.borrar(id),
            ),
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
    final colorTipo = s.tipo == TipoMovimiento.gasto
        ? colores.gasto
        : colores.ingreso;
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
                          _PildoraCategoria(
                            categoria: s.categoria,
                            onTap: _elegirCategoria,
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
                          if (cuenta != null)
                            ChipOpcion(
                              icono: iconoDe(cuenta.icono),
                              colorIcono: Color(cuenta.color),
                              texto: cuenta.nombre,
                              etiqueta: 'Cuenta: ${cuenta.nombre}',
                              onTap: _elegirCuenta,
                            ),
                          const SizedBox(width: 8),
                          ChipOpcion(
                            icono: Icons.calendar_today_rounded,
                            texto: etiquetaDiaCorta(_fecha),
                            etiqueta: 'Fecha: ${etiquetaDiaLarga(_fecha)}',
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
                      conCategoria: s.categoria != null,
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

/// Categoría elegida (o invitación a elegirla) encima del importe.
class _PildoraCategoria extends StatelessWidget {
  const _PildoraCategoria({required this.categoria, required this.onTap});

  final Categoria? categoria;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final c = categoria;
    return Semantics(
      button: true,
      label: c == null ? 'Elegir categoría' : 'Categoría: ${c.nombre}. Cambiar',
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Container(
            key: ValueKey(c?.id),
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
            decoration: BoxDecoration(
              color: c == null
                  ? colores.tarjeta
                  : Color(c.color).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (c == null)
                  SizedBox.square(
                    dimension: 36,
                    child: Icon(
                      Icons.grid_view_rounded,
                      size: 18,
                      color: colores.textoSuave,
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
                    c?.nombre ?? 'Sin categoría',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: c == null ? colores.textoSuave : null,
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

/// "Guardar" si ya hay categoría; si no, "Elegir categoría".
class _BotonPrincipal extends StatelessWidget {
  const _BotonPrincipal({
    required this.alto,
    required this.color,
    required this.conCategoria,
    required this.onTap,
  });

  final double alto;
  final Color color;
  final bool conCategoria;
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
              key: ValueKey(conCategoria),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  conCategoria ? Icons.check_rounded : Icons.grid_view_rounded,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  conCategoria ? 'Guardar' : 'Elegir categoría',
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
