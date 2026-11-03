import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colores_tino.dart';
import '../../core/utils/dinero.dart';
import '../../data/database/app_database.dart';
import '../../data/models/estado_presupuestos.dart';
import '../../providers/datos_providers.dart';
import '../../providers/presupuestos_providers.dart';
import '../../widgets/icono_circular.dart';
import '../../widgets/pulsable.dart';
import '../gestion/widgets/formulario.dart';
import 'widgets/iconos_presupuesto.dart';

/// Crear o editar un presupuesto de categoría, o el límite global.
///
/// - /presupuestos/nuevo → uno nuevo
/// - /presupuestos/3     → editar el 3
/// - /presupuestos/global → el global (solo tiene importe)
class EditarPresupuestoScreen extends ConsumerStatefulWidget {
  const EditarPresupuestoScreen({
    super.key,
    this.presupuestoId,
    this.global = false,
  });

  final int? presupuestoId;
  final bool global;

  @override
  ConsumerState<EditarPresupuestoScreen> createState() =>
      _EditarPresupuestoScreenState();
}

class _EditarPresupuestoScreenState
    extends ConsumerState<EditarPresupuestoScreen> {
  final _importe = TextEditingController();
  final Set<int> _seleccion = {};

  /// Como estaba al abrir (para "Deshacer" al borrar). Null si es nuevo.
  PresupuestoConCategorias? _original;
  int? _globalOriginal;

  String? _errorImporte;
  String? _errorCategorias;

  bool get _existe =>
      widget.global ? _globalOriginal != null : _original != null;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _importe.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final repositorio = ref.read(presupuestosRepositoryProvider);
    if (widget.global) {
      final global = await repositorio.obtenerGlobal();
      if (global == null || !mounted) return;
      setState(() {
        _globalOriginal = global;
        _importe.text = importeParaEditar(global);
      });
    } else if (widget.presupuestoId != null) {
      final todos = await repositorio.obtenerTodos();
      final p = todos
          .where((p) => p.presupuesto.id == widget.presupuestoId)
          .firstOrNull;
      if (p == null || !mounted) return;
      setState(() {
        _original = p;
        _importe.text = importeParaEditar(p.presupuesto.importe);
        _seleccion.addAll(p.categorias.map((c) => c.id));
      });
    }
  }

  void _alternar(int categoriaId) {
    HapticFeedback.selectionClick();
    setState(() {
      _errorCategorias = null;
      if (!_seleccion.remove(categoriaId)) _seleccion.add(categoriaId);
    });
  }

  Future<void> _guardar() async {
    final importe = parsearImporte(_importe.text);
    setState(() {
      _errorImporte = importe == null || importe <= 0
          ? 'Escribe un importe mayor que cero'
          : null;
      _errorCategorias = !widget.global && _seleccion.isEmpty
          ? 'Elige al menos una categoría'
          : null;
    });
    if (_errorImporte != null || _errorCategorias != null) {
      HapticFeedback.heavyImpact();
      return;
    }

    final repositorio = ref.read(presupuestosRepositoryProvider);
    final original = _original;
    if (widget.global) {
      await repositorio.guardarGlobal(importe);
    } else if (original == null) {
      await repositorio.crear(importe!, {..._seleccion});
    } else {
      await repositorio.guardar(original.presupuesto.id, importe!, {
        ..._seleccion,
      });
    }
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    _avisar(_existe ? 'Cambios guardados' : 'Presupuesto creado');
    context.pop();
  }

  Future<void> _borrar() async {
    final repositorio = ref.read(presupuestosRepositoryProvider);
    final original = _original;
    final globalOriginal = _globalOriginal;
    if (widget.global && globalOriginal != null) {
      await repositorio.guardarGlobal(null);
      if (!mounted) return;
      _avisar(
        'Límite global quitado',
        deshacer: () => repositorio.guardarGlobal(globalOriginal),
      );
    } else if (original != null) {
      await repositorio.borrar(original.presupuesto.id);
      if (!mounted) return;
      _avisar(
        'Presupuesto borrado',
        // Se vuelve a crear igual (con otro id, pero no se nota).
        deshacer: () => repositorio.crear(original.presupuesto.importe, {
          for (final c in original.categorias) c.id,
        }),
      );
    }
    HapticFeedback.mediumImpact();
    if (mounted) context.pop();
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

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final titulo = widget.global
        ? 'Presupuesto global'
        : (_existe ? 'Editar presupuesto' : 'Nuevo presupuesto');

    // Categorías de gasto activas y, por si acaso, las archivadas que ya
    // estuvieran en este presupuesto (para no quitarlas sin querer).
    final activas = ref.watch(categoriasDeTipoProvider(TipoCategoria.gasto));
    final categorias = [
      ...activas,
      ...?_original?.categorias.where((c) => !activas.any((a) => a.id == c.id)),
    ];
    final elegidas = [
      for (final c in categorias)
        if (_seleccion.contains(c.id)) c,
    ];

    // En qué otro presupuesto está ya cada categoría.
    final otros = {
      for (final p in ref.watch(presupuestosProvider).value ?? const [])
        if (p.presupuesto.id != widget.presupuestoId)
          for (final c in p.categorias) c.id: p.nombre,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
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
          0,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          // Vista previa: icono(s) y nombre.
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: IconosPresupuesto(
                    key: ValueKey(elegidas.map((c) => c.id).join(',')),
                    categorias: elegidas,
                    tamano: 64,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.global
                      ? 'Todos los gastos del mes'
                      : (elegidas.isEmpty
                            ? 'Elige las categorías'
                            : elegidas.map((c) => c.nombre).join(' + ')),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: !widget.global && elegidas.isEmpty
                        ? colores.textoSuave
                        : null,
                  ),
                ),
              ],
            ),
          ),
          SeccionFormulario(
            titulo: 'Límite al mes',
            ayuda: 'Cada mes empieza de cero: lo que sobra no se acumula.',
            child: TextField(
              controller: _importe,
              autofocus: !_existe && widget.global,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              decoration: decoracionCampo(
                context,
                pista: '0,00',
                sufijo: '€',
                error: _errorImporte,
              ),
              onChanged: (_) {
                if (_errorImporte != null) {
                  setState(() => _errorImporte = null);
                }
              },
            ),
          ),
          if (!widget.global)
            SeccionFormulario(
              titulo: 'Categorías',
              ayuda:
                  'Si eliges varias, el límite es para la suma de todas '
                  '(por ejemplo, Ropa + Otros).',
              error: _errorCategorias,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in categorias)
                    _ChipCategoria(
                      categoria: c,
                      seleccionada: _seleccion.contains(c.id),
                      enOtro: otros[c.id],
                      onTap: () => _alternar(c.id),
                    ),
                ],
              ),
            ),
          if (_existe) ...[
            Padding(
              padding: const EdgeInsets.only(top: 28),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  foregroundColor: colores.gasto,
                  side: BorderSide(color: colores.borde),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _borrar,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(
                  widget.global ? 'Quitar límite global' : 'Borrar presupuesto',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Categoría que se puede marcar. Si ya está en otro presupuesto lo dice
/// (al marcarla, se pasa a este).
class _ChipCategoria extends StatelessWidget {
  const _ChipCategoria({
    required this.categoria,
    required this.seleccionada,
    required this.enOtro,
    required this.onTap,
  });

  final Categoria categoria;
  final bool seleccionada;
  final String? enOtro;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final color = Color(categoria.color);
    return Semantics(
      button: true,
      selected: seleccionada,
      label: [
        categoria.nombre,
        if (enOtro != null && !seleccionada) 'ahora en $enOtro',
      ].join(', '),
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
          decoration: BoxDecoration(
            color: seleccionada ? color.withValues(alpha: 0.16) : colores.fondo,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: seleccionada ? color : colores.borde,
              width: seleccionada ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconoCircular(
                icono: categoria.icono,
                color: color,
                tamano: 32,
                relleno: seleccionada,
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categoria.nombre,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (enOtro != null && !seleccionada)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: Text(
                        'En $enOtro',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: colores.textoSuave,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
