import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colores_tino.dart';
import '../../data/database/app_database.dart';
import '../../providers/datos_providers.dart';
import 'widgets/formulario.dart';

/// Categorías de gasto o de ingreso: reordenar (el orden es el de los
/// iconos alrededor del anillo), crear, editar y recuperar archivadas.
class CategoriasScreen extends ConsumerStatefulWidget {
  const CategoriasScreen({super.key});

  @override
  ConsumerState<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends ConsumerState<CategoriasScreen> {
  TipoCategoria _tipo = TipoCategoria.gasto;

  /// Orden provisional tras arrastrar (ver CuentasScreen).
  List<Categoria>? _ordenLocal;

  /// [hasta] ya es la posición final (onReorderItem la ajusta).
  void _reordenar(List<Categoria> categorias, int desde, int hasta) {
    final nueva = [...categorias];
    nueva.insert(hasta, nueva.removeAt(desde));
    HapticFeedback.selectionClick();
    setState(() => _ordenLocal = nueva);
    ref.read(categoriasRepositoryProvider).reordenar([
      for (final c in nueva) c.id,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    ref.listen(categoriasProvider, (anterior, siguiente) => _ordenLocal = null);
    // Tipo explícito: sin él, Dart deduce List<Categoria>? por culpa del ??.
    final List<Categoria> categorias =
        _ordenLocal ?? ref.watch(categoriasDeTipoProvider(_tipo));
    final archivadas = [
      for (final c in ref.watch(categoriasArchivadasProvider).value ?? const [])
        if (c.tipo == _tipo) c,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        actions: [
          IconButton(
            tooltip: 'Nueva categoría',
            icon: const Icon(Icons.add_rounded),
            onPressed: () =>
                context.push('/categorias/nueva?tipo=${_tipo.name}'),
          ),
        ],
      ),
      body: ReorderableListView.builder(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        buildDefaultDragHandles: false,
        proxyDecorator: decorarArrastre,
        onReorderItem: (desde, hasta) => _reordenar(categorias, desde, hasta),
        header: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CupertinoSlidingSegmentedControl<TipoCategoria>(
                groupValue: _tipo,
                onValueChanged: (tipo) {
                  if (tipo != null) {
                    setState(() {
                      _tipo = tipo;
                      _ordenLocal = null;
                    });
                  }
                },
                children: const {
                  TipoCategoria.gasto: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Gastos'),
                  ),
                  TipoCategoria.ingreso: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Ingresos'),
                  ),
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                child: Text(
                  _tipo == TipoCategoria.gasto
                      ? 'El orden es el de los iconos alrededor del anillo, '
                            'empezando arriba. Arrastra desde ⠿ para cambiarlo.'
                      : 'Arrastra desde ⠿ para cambiar el orden.',
                  style: TextStyle(fontSize: 13, color: colores.textoSuave),
                ),
              ),
            ],
          ),
        ),
        itemCount: categorias.length,
        itemBuilder: (context, i) {
          final c = categorias[i];
          return Padding(
            key: ValueKey(c.id),
            padding: const EdgeInsets.only(bottom: 8),
            child: FilaGestion(
              icono: c.icono,
              color: Color(c.color),
              nombre: c.nombre,
              indiceReordenar: i,
              onTap: () => context.push('/categorias/${c.id}'),
            ),
          );
        },
        footer: archivadas.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                    child: Text(
                      'ARCHIVADAS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: colores.textoSuave,
                      ),
                    ),
                  ),
                  for (final c in archivadas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FilaGestion(
                        icono: c.icono,
                        color: Color(c.color),
                        nombre: c.nombre,
                        trailing: TextButton(
                          onPressed: () => ref
                              .read(categoriasRepositoryProvider)
                              .archivar(c, archivada: false),
                          child: const Text('Recuperar'),
                        ),
                        onTap: () => context.push('/categorias/${c.id}'),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
