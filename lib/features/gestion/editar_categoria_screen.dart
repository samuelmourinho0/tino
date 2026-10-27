import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/paleta.dart';
import '../../core/theme/colores_tino.dart';
import '../../core/utils/texto.dart';
import '../../data/database/app_database.dart';
import '../../providers/datos_providers.dart';
import 'widgets/formulario.dart';
import 'widgets/selector_color.dart';
import 'widgets/selector_icono.dart';

/// Crear una categoría ([categoriaId] nulo) o editar una existente.
class EditarCategoriaScreen extends ConsumerStatefulWidget {
  const EditarCategoriaScreen({
    super.key,
    this.categoriaId,
    this.tipoInicial = TipoCategoria.gasto,
  });

  final int? categoriaId;

  /// Tipo con el que se crea (la pestaña que estaba abierta).
  final TipoCategoria tipoInicial;

  @override
  ConsumerState<EditarCategoriaScreen> createState() =>
      _EditarCategoriaScreenState();
}

class _EditarCategoriaScreenState extends ConsumerState<EditarCategoriaScreen> {
  final _nombre = TextEditingController();
  late TipoCategoria _tipo = widget.tipoInicial;
  String _icono = 'otros';
  late int _color = _colorLibre();

  Categoria? _original;
  String? _errorNombre;

  bool get _esNueva => widget.categoriaId == null;

  @override
  void initState() {
    super.initState();
    _nombre.addListener(() => setState(() {}));
    if (!_esNueva) _cargar();
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  /// Para una categoría nueva propone un color que aún no use ninguna de
  /// su tipo, así el anillo se distingue bien.
  int _colorLibre() {
    final usados = {
      for (final c in ref.read(categoriasDeTipoProvider(_tipo))) c.color,
    };
    return Paleta.todos.firstWhere(
      (color) => !usados.contains(color),
      orElse: () => Paleta.naranja,
    );
  }

  Future<void> _cargar() async {
    final c = await ref
        .read(categoriasRepositoryProvider)
        .obtener(widget.categoriaId!);
    if (c == null || !mounted) return;
    setState(() {
      _original = c;
      _nombre.text = c.nombre;
      _tipo = c.tipo;
      _icono = c.icono;
      _color = c.color;
    });
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    // Nombres únicos dentro de cada tipo: el enlace tino://nuevo?categoria=…
    // (fase 6) busca la categoría por su nombre.
    final otras = [
      ...?ref.read(categoriasProvider).value,
      ...?ref.read(categoriasArchivadasProvider).value,
    ].where((c) => c.tipo == _tipo && c.id != widget.categoriaId);
    final repetido = otras.any(
      (c) => normalizarTexto(c.nombre) == normalizarTexto(nombre),
    );

    setState(() {
      _errorNombre = nombre.isEmpty
          ? 'Ponle un nombre'
          : (repetido ? 'Ya existe una categoría con ese nombre' : null);
    });
    if (_errorNombre != null) {
      HapticFeedback.heavyImpact();
      return;
    }

    final repositorio = ref.read(categoriasRepositoryProvider);
    final original = _original;
    if (original == null) {
      await repositorio.crear(
        CategoriasCompanion.insert(
          nombre: nombre,
          icono: _icono,
          color: _color,
          tipo: _tipo,
        ),
      );
    } else {
      await repositorio.guardar(
        original.copyWith(nombre: nombre, icono: _icono, color: _color),
      );
    }
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    _avisar(original == null ? 'Categoría creada' : 'Cambios guardados');
    context.pop();
  }

  Future<void> _alternarArchivo() async {
    final original = _original;
    if (original == null) return;
    final repositorio = ref.read(categoriasRepositoryProvider);
    final archivar = !original.archivada;

    if (archivar &&
        ref.read(categoriasDeTipoProvider(original.tipo)).length <= 1) {
      _avisar(
        'Necesitas al menos una categoría de '
        '${original.tipo == TipoCategoria.gasto ? 'gasto' : 'ingreso'}',
      );
      return;
    }
    await repositorio.archivar(original, archivada: archivar);
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    _avisar(
      archivar ? 'Categoría archivada' : 'Categoría recuperada',
      deshacer: () => repositorio.archivar(original, archivada: !archivar),
    );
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

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final original = _original;

    return Scaffold(
      appBar: AppBar(
        title: Text(_esNueva ? 'Nueva categoría' : 'Editar categoría'),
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
          VistaPrevia(
            icono: _icono,
            color: Color(_color),
            nombre: _nombre.text,
            textoVacio: 'Nueva categoría',
          ),
          SeccionFormulario(
            titulo: 'Nombre',
            child: TextField(
              controller: _nombre,
              autofocus: _esNueva,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: decoracionCampo(
                context,
                pista: _tipo == TipoCategoria.gasto
                    ? 'Por ejemplo, Gimnasio'
                    : 'Por ejemplo, Clases particulares',
                error: _errorNombre,
              ),
            ),
          ),
          // El tipo solo se elige al crearla: cambiarlo después convertiría
          // de golpe todos sus gastos en ingresos (o al revés).
          if (_esNueva)
            SeccionFormulario(
              titulo: 'Tipo',
              child: CupertinoSlidingSegmentedControl<TipoCategoria>(
                groupValue: _tipo,
                onValueChanged: (tipo) {
                  if (tipo != null) setState(() => _tipo = tipo);
                },
                children: const {
                  TipoCategoria.gasto: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Gasto'),
                  ),
                  TipoCategoria.ingreso: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Ingreso'),
                  ),
                },
              ),
            ),
          SeccionFormulario(
            titulo: 'Color',
            child: SelectorColor(
              seleccionado: _color,
              onCambiar: (color) => setState(() => _color = color),
            ),
          ),
          SeccionFormulario(
            titulo: 'Icono',
            child: SelectorIcono(
              seleccionado: _icono,
              color: Color(_color),
              onCambiar: (icono) => setState(() => _icono = icono),
            ),
          ),
          if (original != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 28),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  foregroundColor: original.archivada ? null : colores.gasto,
                  side: BorderSide(color: colores.borde),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _alternarArchivo,
                icon: Icon(
                  original.archivada
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                ),
                label: Text(
                  original.archivada
                      ? 'Recuperar categoría'
                      : 'Archivar categoría',
                ),
              ),
            ),
            if (!original.archivada)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  'Al archivarla desaparece del anillo y de los selectores, '
                  'pero sus movimientos se conservan y siguen contando.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: colores.textoSuave),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
