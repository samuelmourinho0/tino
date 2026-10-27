import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/fechas.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/datos_providers.dart';
import '../../../widgets/icono_circular.dart';
import '../../../widgets/pulsable.dart';

// Hojas inferiores (bottom sheets) para elegir categoría, cuenta y fecha.
// Cada función abre la hoja y devuelve lo elegido, o null si se cierra sin
// elegir nada.

/// Rejilla de categorías del [tipo] indicado.
Future<Categoria?> mostrarSelectorCategoria(
  BuildContext context, {
  required TipoCategoria tipo,
  int? seleccionadaId,
}) {
  return showModalBottomSheet<Categoria>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _SelectorCategoria(tipo: tipo, seleccionadaId: seleccionadaId),
  );
}

class _SelectorCategoria extends ConsumerWidget {
  const _SelectorCategoria({required this.tipo, this.seleccionadaId});

  final TipoCategoria tipo;
  final int? seleccionadaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias = ref.watch(categoriasDeTipoProvider(tipo));
    final media = MediaQuery.of(context);
    // La altura de cada celda depende del tamaño de letra del sistema, para
    // que los nombres nunca se corten aunque tengas el texto grande.
    final altoCelda = 54 + 8 + media.textScaler.scale(12) * 1.25 * 2 + 4;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.72),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TituloHoja(
            tipo == TipoCategoria.gasto
                ? 'Categoría del gasto'
                : 'Categoría del ingreso',
          ),
          Flexible(
            child: GridView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(
                12,
                4,
                12,
                16 + media.padding.bottom,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisExtent: altoCelda,
                mainAxisSpacing: 8,
                crossAxisSpacing: 4,
              ),
              itemCount: categorias.length,
              itemBuilder: (context, i) {
                final categoria = categorias[i];
                return _CeldaCategoria(
                  categoria: categoria,
                  seleccionada: categoria.id == seleccionadaId,
                  onTap: () => Navigator.pop(context, categoria),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CeldaCategoria extends StatelessWidget {
  const _CeldaCategoria({
    required this.categoria,
    required this.seleccionada,
    required this.onTap,
  });

  final Categoria categoria;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: seleccionada,
      label: categoria.nombre,
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        escala: 0.9,
        child: Column(
          children: [
            IconoCircular(
              icono: categoria.icono,
              color: Color(categoria.color),
              tamano: 54,
              relleno: seleccionada,
            ),
            const SizedBox(height: 8),
            Text(
              categoria.nombre,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, height: 1.25),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lista de cuentas activas.
Future<Cuenta?> mostrarSelectorCuenta(
  BuildContext context, {
  int? seleccionadaId,
}) {
  return showModalBottomSheet<Cuenta>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SelectorCuenta(seleccionadaId: seleccionadaId),
  );
}

class _SelectorCuenta extends ConsumerWidget {
  const _SelectorCuenta({this.seleccionadaId});

  final int? seleccionadaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cuentas = ref.watch(cuentasProvider).value ?? const [];
    final media = MediaQuery.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.72),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _TituloHoja('Cuenta'),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.only(bottom: 12 + media.padding.bottom),
              children: [
                for (final cuenta in cuentas)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: IconoCircular(
                      icono: cuenta.icono,
                      color: Color(cuenta.color),
                    ),
                    title: Text(cuenta.nombre),
                    trailing: cuenta.id == seleccionadaId
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, cuenta),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Atajos (Hoy, Ayer, Anteayer) y un selector de fecha de estilo iOS.
Future<DateTime?> mostrarSelectorFecha(BuildContext context, DateTime inicial) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SelectorFecha(inicial: inicial),
  );
}

class _SelectorFecha extends StatefulWidget {
  const _SelectorFecha({required this.inicial});

  final DateTime inicial;

  @override
  State<_SelectorFecha> createState() => _SelectorFechaState();
}

class _SelectorFechaState extends State<_SelectorFecha> {
  late DateTime _fecha = widget.inicial;

  @override
  Widget build(BuildContext context) {
    final hoy = soloDia(DateTime.now());
    final atajos = [
      ('Hoy', hoy),
      ('Ayer', DateTime(hoy.year, hoy.month, hoy.day - 1)),
      ('Anteayer', DateTime(hoy.year, hoy.month, hoy.day - 2)),
    ];
    final media = MediaQuery.of(context);
    // En pantallas bajitas la rueda de fechas se hace algo más pequeña.
    final altoRueda = (media.size.height * 0.24).clamp(150.0, 216.0);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 12 + media.padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _TituloHoja('Fecha'),
          Row(
            children: [
              for (final (i, (texto, fecha)) in atajos.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _BotonAtajo(
                    texto: texto,
                    seleccionado: mismoDia(fecha, _fecha),
                    onTap: () => Navigator.pop(context, fecha),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(
            height: altoRueda,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              dateOrder: DatePickerDateOrder.dmy,
              initialDateTime: _fecha,
              onDateTimeChanged: (fecha) => setState(() => _fecha = fecha),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.pop(context, _fecha),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }
}

class _BotonAtajo extends StatelessWidget {
  const _BotonAtajo({
    required this.texto,
    required this.seleccionado,
    required this.onTap,
  });

  final String texto;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primario = Theme.of(context).colorScheme.primary;
    return Pulsable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: seleccionado ? primario : primario.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: seleccionado ? Colors.white : primario,
          ),
        ),
      ),
    );
  }
}

class _TituloHoja extends StatelessWidget {
  const _TituloHoja(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: context.colores.textoSuave,
        ),
      ),
    );
  }
}
