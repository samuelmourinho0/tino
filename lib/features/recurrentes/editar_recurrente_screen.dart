import 'package:drift/drift.dart' show Value;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colores_tino.dart';
import '../../core/utils/dinero.dart';
import '../../core/utils/fechas.dart';
import '../../data/database/app_database.dart';
import '../../data/models/repeticion.dart';
import '../../providers/datos_providers.dart';
import '../../providers/recurrentes_providers.dart';
import '../../widgets/icono_circular.dart';
import '../../widgets/pulsable.dart';
import '../../widgets/selectores.dart';
import '../gestion/widgets/formulario.dart';
import '../nuevo_movimiento/widgets/cuentas_transferencia.dart';
import '../nuevo_movimiento/widgets/selector_tipo.dart';

/// Crear ([recurrenteId] nulo) o editar un movimiento recurrente.
class EditarRecurrenteScreen extends ConsumerStatefulWidget {
  const EditarRecurrenteScreen({super.key, this.recurrenteId});

  final int? recurrenteId;

  @override
  ConsumerState<EditarRecurrenteScreen> createState() =>
      _EditarRecurrenteScreenState();
}

class _EditarRecurrenteScreenState
    extends ConsumerState<EditarRecurrenteScreen> {
  final _importe = TextEditingController();
  final _nota = TextEditingController();

  TipoMovimiento _tipo = TipoMovimiento.gasto;
  int? _categoriaId;

  /// Cuentas elegidas a mano (si no, se proponen solas).
  int? _cuentaId;
  int? _destinoId;

  Frecuencia _frecuencia = Frecuencia.mensual;
  int _intervalo = 1;
  DateTime _proxima = soloDia(DateTime.now());
  DateTime? _fin;
  bool _activo = true;

  Recurrente? _original;
  String? _errorImporte;
  String? _errorCategoria;
  String? _errorFin;

  bool get _esNuevo => widget.recurrenteId == null;
  Repeticion get _repeticion => Repeticion(_frecuencia, _intervalo);

  /// Si cambia cuándo se repite, la serie vuelve a empezar desde la
  /// próxima fecha (su día pasa a ser el de referencia).
  bool get _cambiaCalendario {
    final o = _original;
    return o == null ||
        _frecuencia != o.frecuencia ||
        _intervalo != o.intervalo ||
        _proxima != o.proximaFecha;
  }

  /// Primer día de la serie: el que manda en los mensuales (un 31 sigue
  /// siendo 31 aunque la próxima caiga un 30).
  DateTime get _inicioSerie =>
      _cambiaCalendario ? _proxima : _original!.fechaInicio;

  @override
  void initState() {
    super.initState();
    if (!_esNuevo) _cargar();
  }

  @override
  void dispose() {
    _importe.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final r = await ref
        .read(recurrentesRepositoryProvider)
        .obtener(widget.recurrenteId!);
    if (r == null || !mounted) return;
    setState(() {
      _original = r;
      _tipo = r.tipo;
      _importe.text = importeParaEditar(r.importe);
      _nota.text = r.nota;
      _categoriaId = r.categoriaId;
      _cuentaId = r.cuentaId;
      _destinoId = r.cuentaDestinoId;
      _frecuencia = r.frecuencia;
      _intervalo = r.intervalo;
      _proxima = r.proximaFecha;
      _fin = r.fechaFin;
      _activo = r.activo;
    });
  }

  // ---------------------------------------------------------------------
  // Lo elegido, ya resuelto (como en la pantalla de añadir)
  // ---------------------------------------------------------------------

  /// La categoría elegida, si vale para el tipo actual.
  Categoria? _buscarCategoria(List<Categoria> todas) {
    if (_tipo == TipoMovimiento.transferencia) return null;
    final tipo = _tipo == TipoMovimiento.ingreso
        ? TipoCategoria.ingreso
        : TipoCategoria.gasto;
    return todas
        .where((c) => c.id == _categoriaId && c.tipo == tipo)
        .firstOrNull;
  }

  /// Cuenta de origen y de destino: las elegidas o, si no, la última usada
  /// y la primera distinta.
  (Cuenta?, Cuenta?) _resolverCuentas(List<Cuenta> cuentas, int? ultimaId) {
    Cuenta? buscar(int? id) =>
        id == null ? null : cuentas.where((c) => c.id == id).firstOrNull;
    final origen = buscar(_cuentaId) ?? buscar(ultimaId) ?? cuentas.firstOrNull;
    final elegido = buscar(_destinoId);
    final destino = elegido != null && elegido.id != origen?.id
        ? elegido
        : cuentas.where((c) => c.id != origen?.id).firstOrNull;
    return (origen, destino);
  }

  // Versiones para los callbacks (ref.read; en build se usa ref.watch).
  Categoria? get _categoria =>
      _buscarCategoria(ref.read(categoriasProvider).value ?? const []);
  (Cuenta?, Cuenta?) get _cuentas => _resolverCuentas(
    ref.read(cuentasProvider).value ?? const [],
    ref.read(ultimaCuentaIdProvider).value,
  );

  // ---------------------------------------------------------------------
  // Acciones
  // ---------------------------------------------------------------------

  void _cambiarTipo(TipoMovimiento tipo) => setState(() {
    // Una categoría de gasto no vale para un ingreso (ni al revés).
    if ((_tipo == TipoMovimiento.ingreso) != (tipo == TipoMovimiento.ingreso)) {
      _categoriaId = null;
    }
    _tipo = tipo;
    _errorCategoria = null;
  });

  Future<void> _elegirCategoria() async {
    final elegida = await mostrarSelectorCategoria(
      context,
      tipo: _tipo == TipoMovimiento.ingreso
          ? TipoCategoria.ingreso
          : TipoCategoria.gasto,
      seleccionadaId: _categoriaId,
    );
    if (elegida != null) {
      setState(() {
        _categoriaId = elegida.id;
        _errorCategoria = null;
      });
    }
  }

  Future<void> _elegirOrigen() async {
    final (origen, destino) = _cuentas;
    final elegida = await mostrarSelectorCuenta(
      context,
      seleccionadaId: origen?.id,
    );
    if (elegida == null) return;
    setState(() {
      if (elegida.id == destino?.id) _destinoId = origen?.id;
      _cuentaId = elegida.id;
    });
  }

  Future<void> _elegirDestino() async {
    final (origen, destino) = _cuentas;
    final elegida = await mostrarSelectorCuenta(
      context,
      seleccionadaId: destino?.id,
    );
    if (elegida == null) return;
    setState(() {
      if (elegida.id == origen?.id) _cuentaId = destino?.id;
      _destinoId = elegida.id;
    });
  }

  void _intercambiar() {
    final (origen, destino) = _cuentas;
    setState(() {
      _cuentaId = destino?.id;
      _destinoId = origen?.id;
    });
  }

  Future<void> _elegirProxima() async {
    final hoy = soloDia(DateTime.now());
    final elegida = await mostrarSelectorFecha(
      context,
      _proxima,
      titulo: 'Próxima vez',
      atajos: [
        ('Hoy', hoy),
        ('Mañana', DateTime(hoy.year, hoy.month, hoy.day + 1)),
        ('Día 1', DateTime(hoy.year, hoy.month + 1)),
      ],
    );
    if (elegida != null) setState(() => _proxima = soloDia(elegida));
  }

  Future<void> _elegirFin() async {
    final elegida = await mostrarSelectorFecha(
      context,
      _fin ?? DateTime(_proxima.year + 1, _proxima.month, _proxima.day),
      titulo: 'Última vez',
      atajos: const [],
    );
    if (elegida != null) {
      setState(() {
        _fin = soloDia(elegida);
        _errorFin = null;
      });
    }
  }

  Future<void> _guardar() async {
    final importe = parsearImporte(_importe.text);
    final categoria = _categoria;
    final (origen, destino) = _cuentas;
    final esTransferencia = _tipo == TipoMovimiento.transferencia;
    final fin = _fin;
    setState(() {
      _errorImporte = importe == null || importe <= 0
          ? 'Escribe un importe mayor que cero'
          : null;
      _errorCategoria = !esTransferencia && categoria == null
          ? 'Elige una categoría'
          : null;
      _errorFin = fin != null && fin.isBefore(_proxima)
          ? 'La última vez no puede ser antes de la próxima'
          : null;
    });
    if (_errorImporte != null ||
        _errorCategoria != null ||
        _errorFin != null ||
        origen == null) {
      HapticFeedback.heavyImpact();
      return;
    }
    if (esTransferencia && destino == null) {
      _avisar('Para transferir necesitas al menos dos cuentas');
      return;
    }

    final repositorio = ref.read(recurrentesRepositoryProvider);
    final original = _original;
    final nota = _nota.text.trim();
    final int id;

    if (original == null) {
      id = await repositorio.crear(
        RecurrentesCompanion.insert(
          tipo: _tipo,
          importe: importe!,
          cuentaId: origen.id,
          cuentaDestinoId: Value(esTransferencia ? destino?.id : null),
          categoriaId: Value(categoria?.id),
          nota: Value(nota),
          frecuencia: _frecuencia,
          intervalo: Value(_intervalo),
          fechaInicio: _proxima,
          proximaFecha: _proxima,
          fechaFin: Value(fin),
        ),
      );
    } else {
      id = original.id;
      await repositorio.guardar(
        original.copyWith(
          tipo: _tipo,
          importe: importe,
          cuentaId: origen.id,
          cuentaDestinoId: Value(esTransferencia ? destino?.id : null),
          categoriaId: Value(categoria?.id),
          nota: nota,
          frecuencia: _frecuencia,
          intervalo: _intervalo,
          fechaInicio: _inicioSerie,
          proximaFecha: _proxima,
          fechaFin: Value(fin),
          activo: _activo,
        ),
      );
    }

    // Si la próxima es hoy o ya pasó, se apunta ya (sin la hoja de
    // revisión: lo acabas de crear tú).
    final apuntados = await repositorio.generarPendientes(paraRevisar: false);
    final guardado = await repositorio.obtener(id);
    HapticFeedback.mediumImpact();
    if (!mounted) return;

    final cabecera = original == null
        ? 'Recurrente creado'
        : 'Cambios guardados';
    final proxima = guardado == null || guardado.terminado || !guardado.activo
        ? ''
        : '; el próximo, ${_dia(guardado.proximaFecha)}';
    _avisar(switch (apuntados.length) {
      0 =>
        proxima.isEmpty ? cabecera : '$cabecera. El próximo, ${_dia(_proxima)}',
      1 => '$cabecera. Se ha apuntado el de ${_dia(_proxima)}$proxima',
      final n => '$cabecera. Se han apuntado $n movimientos$proxima',
    });
    context.pop();
  }

  /// "hoy", "mañana" o "1 nov".
  static String _dia(DateTime fecha) => etiquetaDiaCorta(fecha).toLowerCase();

  /// Avanza a la siguiente repetición sin apuntar esta.
  Future<void> _saltarProxima() async {
    final original = _original;
    if (original == null) return;
    final repositorio = ref.read(recurrentesRepositoryProvider);
    final saltada = original.proximaFecha;
    final nueva = original.repeticion.siguiente(
      saltada,
      inicio: original.fechaInicio,
    );
    await repositorio.cambiarProximaFecha(original.id, nueva);
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    _avisar(
      'Saltado el de ${_dia(saltada)}. El próximo, ${_dia(nueva)}',
      deshacer: () => repositorio.cambiarProximaFecha(original.id, saltada),
    );
    context.pop();
  }

  Future<void> _borrar() async {
    final original = _original;
    if (original == null) return;
    final confirmado = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('¿Borrar este recurrente?'),
        content: const Text(
          'Dejará de apuntarse. Lo que ya se apuntó se queda como está.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    await ref.read(recurrentesRepositoryProvider).borrar(original.id);
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    _avisar('Recurrente borrado');
    context.pop();
  }

  void _avisar(String texto, {VoidCallback? deshacer}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(texto),
          action: deshacer == null
              ? null
              : SnackBarAction(label: 'Deshacer', onPressed: deshacer),
        ),
      );
  }

  // ---------------------------------------------------------------------
  // Interfaz
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final original = _original;
    final categoria = _buscarCategoria(
      ref.watch(categoriasProvider).value ?? const [],
    );
    final (origen, destino) = _resolverCuentas(
      ref.watch(cuentasProvider).value ?? const [],
      ref.watch(ultimaCuentaIdProvider).value,
    );
    final esTransferencia = _tipo == TipoMovimiento.transferencia;

    return Scaffold(
      appBar: AppBar(
        title: Text(_esNuevo ? 'Nuevo recurrente' : 'Editar recurrente'),
        actions: [
          TextButton(
            onPressed: _guardar,
            child: const Text(
              'Guardar',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Center(
            child: SelectorTipo(tipo: _tipo, onCambiar: _cambiarTipo),
          ),
          SeccionFormulario(
            titulo: 'Importe',
            error: _errorImporte,
            ayuda: _tipo == TipoMovimiento.ingreso
                ? 'Si cambia un poco cada vez (como la nómina), pon el '
                      'habitual y corrígelo cuando se apunte.'
                : null,
            child: TextField(
              controller: _importe,
              autofocus: _esNuevo,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              decoration: decoracionCampo(context, pista: '0,00', sufijo: '€'),
              onChanged: (_) {
                if (_errorImporte != null) setState(() => _errorImporte = null);
              },
            ),
          ),
          if (esTransferencia)
            SeccionFormulario(
              titulo: 'Cuentas',
              child: CuentasTransferencia(
                origen: origen,
                destino: destino,
                onOrigen: _elegirOrigen,
                onDestino: _elegirDestino,
                onIntercambiar: _intercambiar,
              ),
            )
          else
            SeccionFormulario(
              titulo: 'Categoría y cuenta',
              error: _errorCategoria,
              child: Column(
                children: [
                  _FilaEleccion(
                    etiqueta: 'Categoría',
                    valor: categoria?.nombre ?? 'Elegir',
                    icono: categoria == null
                        ? null
                        : IconoCircular(
                            icono: categoria.icono,
                            color: Color(categoria.color),
                            tamano: 32,
                            relleno: true,
                          ),
                    onTap: _elegirCategoria,
                  ),
                  const Divider(height: 12),
                  _FilaEleccion(
                    etiqueta: 'Cuenta',
                    valor: origen?.nombre ?? 'Elegir',
                    icono: origen == null
                        ? null
                        : IconoCircular(
                            icono: origen.icono,
                            color: Color(origen.color),
                            tamano: 32,
                          ),
                    onTap: _elegirOrigen,
                  ),
                ],
              ),
            ),
          SeccionFormulario(
            titulo: 'Nota',
            child: TextField(
              controller: _nota,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: decoracionCampo(
                context,
                pista: switch (_tipo) {
                  TipoMovimiento.gasto => 'Por ejemplo, Spotify',
                  TipoMovimiento.ingreso => 'Por ejemplo, Nómina',
                  TipoMovimiento.transferencia => 'Por ejemplo, Ahorro',
                },
              ),
            ),
          ),
          SeccionFormulario(
            titulo: 'Se repite',
            ayuda: _repeticion.describir(_inicioSerie),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CupertinoSlidingSegmentedControl<Frecuencia>(
                  groupValue: _frecuencia,
                  onValueChanged: (f) {
                    if (f != null) setState(() => _frecuencia = f);
                  },
                  children: const {
                    Frecuencia.diaria: _Segmento('Día'),
                    Frecuencia.semanal: _Segmento('Semana'),
                    Frecuencia.mensual: _Segmento('Mes'),
                    Frecuencia.anual: _Segmento('Año'),
                  },
                ),
                const SizedBox(height: 8),
                _SelectorIntervalo(
                  repeticion: _repeticion,
                  onCambiar: (n) => setState(() => _intervalo = n),
                ),
              ],
            ),
          ),
          SeccionFormulario(
            titulo: 'Cuándo',
            error: _errorFin,
            ayuda: _proxima.isAfter(soloDia(DateTime.now()))
                ? null
                : 'Es hoy o ya pasó: se apuntará al guardar.',
            child: Column(
              children: [
                _FilaEleccion(
                  etiqueta: 'Próxima vez',
                  valor: etiquetaDiaLarga(_proxima),
                  onTap: _elegirProxima,
                ),
                const Divider(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Termina'),
                  subtitle: Text(
                    _fin == null
                        ? 'Nunca'
                        : 'Última vez como muy tarde el '
                              '${etiquetaDiaCorta(_fin!)}',
                  ),
                  value: _fin != null,
                  onChanged: (termina) => termina
                      ? _elegirFin()
                      : setState(() {
                          _fin = null;
                          _errorFin = null;
                        }),
                ),
                if (original != null) ...[
                  const Divider(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Activo'),
                    subtitle: Text(
                      _activo
                          ? 'Se apunta solo cuando toca'
                          : 'En pausa: no se apunta nada',
                    ),
                    value: _activo,
                    onChanged: (activo) => setState(() => _activo = activo),
                  ),
                ],
              ],
            ),
          ),
          if (original != null && original.activo && !original.terminado)
            Padding(
              padding: const EdgeInsets.only(top: 28),
              child: OutlinedButton.icon(
                style: _estiloBoton(colores),
                onPressed: _saltarProxima,
                icon: const Icon(Icons.skip_next_rounded),
                label: Text(
                  'Saltar la del ${etiquetaDiaCorta(original.proximaFecha).toLowerCase()}',
                ),
              ),
            ),
          if (original != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton.icon(
                style: _estiloBoton(colores, color: colores.gasto),
                onPressed: _borrar,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Borrar recurrente'),
              ),
            ),
        ],
      ),
    );
  }

  static ButtonStyle _estiloBoton(ColoresTino colores, {Color? color}) =>
      OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        foregroundColor: color,
        side: BorderSide(color: colores.borde),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
}

class _Segmento extends StatelessWidget {
  const _Segmento(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(texto),
  );
}

/// "Cada [−] 2 [+] semanas".
class _SelectorIntervalo extends StatelessWidget {
  const _SelectorIntervalo({required this.repeticion, required this.onCambiar});

  final Repeticion repeticion;
  final ValueChanged<int> onCambiar;

  @override
  Widget build(BuildContext context) {
    final n = repeticion.intervalo;
    return Row(
      children: [
        const Text('Cada'),
        const Spacer(),
        IconButton(
          tooltip: 'Menos',
          icon: const Icon(Icons.remove_circle_outline_rounded),
          onPressed: n > 1 ? () => onCambiar(n - 1) : null,
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$n',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          tooltip: 'Más',
          icon: const Icon(Icons.add_circle_outline_rounded),
          onPressed: n < 99 ? () => onCambiar(n + 1) : null,
        ),
        SizedBox(
          width: 72,
          child: Text(repeticion.unidad, textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

/// Fila "Categoría      [icono] Comida/Súper ›" que abre un selector.
class _FilaEleccion extends StatelessWidget {
  const _FilaEleccion({
    required this.etiqueta,
    required this.valor,
    required this.onTap,
    this.icono,
  });

  final String etiqueta;
  final String valor;
  final Widget? icono;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Semantics(
      button: true,
      label: '$etiqueta: $valor. Cambiar',
      excludeSemantics: true,
      child: Pulsable(
        escala: 0.98,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Text(etiqueta),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (icono != null) ...[icono!, const SizedBox(width: 8)],
                    Flexible(
                      child: Text(
                        valor,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colores.textoSuave),
            ],
          ),
        ),
      ),
    );
  }
}
