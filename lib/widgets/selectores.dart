import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/colores_tino.dart';
import '../core/utils/dinero.dart';
import '../core/utils/fechas.dart';
import '../data/database/app_database.dart';
import '../data/models/repeticion.dart';
import '../providers/datos_providers.dart';
import 'icono_circular.dart';
import 'pulsable.dart';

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

/// Lista de cuentas activas, con su saldo actual.
Future<Cuenta?> mostrarSelectorCuenta(
  BuildContext context, {
  int? seleccionadaId,
}) async {
  final eleccion = await showModalBottomSheet<({Cuenta? cuenta})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SelectorCuenta(seleccionadaId: seleccionadaId),
  );
  return eleccion?.cuenta;
}

/// Como [mostrarSelectorCuenta], pero con "Todas las cuentas" al principio.
///
/// Devuelve un record para distinguir dos casos que con un simple `int?` se
/// confundirían: null si se cierra sin elegir, y `(cuentaId: null)` si se
/// elige "Todas".
Future<({int? cuentaId})?> mostrarFiltroCuenta(
  BuildContext context, {
  int? seleccionadaId,
}) async {
  final eleccion = await showModalBottomSheet<({Cuenta? cuenta})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _SelectorCuenta(seleccionadaId: seleccionadaId, conTodas: true),
  );
  return eleccion == null ? null : (cuentaId: eleccion.cuenta?.id);
}

class _SelectorCuenta extends ConsumerWidget {
  const _SelectorCuenta({this.seleccionadaId, this.conTodas = false});

  final int? seleccionadaId;
  final bool conTodas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = context.colores;
    final cuentas = ref.watch(cuentasProvider).value ?? const [];
    final saldos = ref.watch(saldosCuentasProvider).value ?? const {};
    final total = cuentas
        .where((c) => c.incluidaEnTotal)
        .fold(0, (suma, c) => suma + (saldos[c.id] ?? 0));
    final media = MediaQuery.of(context);
    final check = Icon(
      Icons.check_circle_rounded,
      color: Theme.of(context).colorScheme.primary,
    );

    Widget fila({
      required Widget icono,
      required String nombre,
      required int saldo,
      required bool seleccionada,
      required VoidCallback onTap,
    }) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        leading: icono,
        title: Text(nombre, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatearImporte(saldo),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: saldo < 0 ? colores.gasto : colores.textoSuave,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            // Hueco fijo para el check: así los saldos quedan alineados.
            SizedBox(width: 32, child: seleccionada ? check : null),
          ],
        ),
        onTap: onTap,
      );
    }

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
                if (conTodas)
                  fila(
                    icono: IconoCircular(
                      icono: 'cartera',
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    nombre: 'Todas las cuentas',
                    saldo: total,
                    seleccionada: seleccionadaId == null,
                    onTap: () => Navigator.pop(context, (cuenta: null)),
                  ),
                for (final cuenta in cuentas)
                  fila(
                    icono: IconoCircular(
                      icono: cuenta.icono,
                      color: Color(cuenta.color),
                    ),
                    nombre: cuenta.nombre,
                    saldo: saldos[cuenta.id] ?? cuenta.saldoInicial,
                    seleccionada: cuenta.id == seleccionadaId,
                    onTap: () => Navigator.pop(context, (cuenta: cuenta)),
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
///
/// Con [atajos] se cambian los botones rápidos (una lista vacía los quita).
Future<DateTime?> mostrarSelectorFecha(
  BuildContext context,
  DateTime inicial, {
  String titulo = 'Fecha',
  List<(String, DateTime)>? atajos,
}) async {
  final eleccion = await showModalBottomSheet<FechaYRepeticion>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _SelectorFecha(inicial: inicial, titulo: titulo, atajos: atajos),
  );
  return eleccion?.fecha;
}

/// Fecha elegida y, si se pidió, cada cuánto se repite (null = no se
/// repite).
typedef FechaYRepeticion = ({DateTime fecha, Repeticion? repeticion});

/// Como [mostrarSelectorFecha] pero con una fila "Repetir" debajo (para
/// convertir lo que se apunta en un recurrente).
Future<FechaYRepeticion?> mostrarSelectorFechaYRepeticion(
  BuildContext context,
  DateTime inicial,
  Repeticion? repeticion,
) {
  return showModalBottomSheet<FechaYRepeticion>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SelectorFecha(
      inicial: inicial,
      titulo: 'Fecha',
      conRepeticion: true,
      repeticionInicial: repeticion,
    ),
  );
}

class _SelectorFecha extends StatefulWidget {
  const _SelectorFecha({
    required this.inicial,
    required this.titulo,
    this.atajos,
    this.conRepeticion = false,
    this.repeticionInicial,
  });

  final DateTime inicial;
  final String titulo;
  final List<(String, DateTime)>? atajos;
  final bool conRepeticion;
  final Repeticion? repeticionInicial;

  @override
  State<_SelectorFecha> createState() => _SelectorFechaState();
}

class _SelectorFechaState extends State<_SelectorFecha> {
  late DateTime _fecha = widget.inicial;
  late Frecuencia? _frecuencia = widget.repeticionInicial?.frecuencia;

  static const _frecuencias = [
    (null, 'No'),
    (Frecuencia.diaria, 'Diario'),
    (Frecuencia.semanal, 'Semanal'),
    (Frecuencia.mensual, 'Mensual'),
    (Frecuencia.anual, 'Anual'),
  ];

  /// Cierra la hoja devolviendo [fecha] y la repetición elegida.
  void _aceptar(DateTime fecha) {
    final frecuencia = _frecuencia;
    Navigator.pop<FechaYRepeticion>(context, (
      fecha: fecha,
      repeticion: frecuencia == null ? null : Repeticion(frecuencia),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final hoy = soloDia(DateTime.now());
    final atajos =
        widget.atajos ??
        [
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
          _TituloHoja(widget.titulo),
          if (atajos.isNotEmpty)
            Row(
              children: [
                for (final (i, (texto, fecha)) in atajos.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _BotonAtajo(
                      texto: texto,
                      seleccionado: mismoDia(fecha, _fecha),
                      onTap: () => _aceptar(fecha),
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
          if (widget.conRepeticion) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.event_repeat_rounded,
                    size: 18,
                    color: context.colores.textoSuave,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Repetir',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: context.colores.textoSuave,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                for (final (i, (frecuencia, texto))
                    in _frecuencias.indexed) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _BotonAtajo(
                      texto: texto,
                      seleccionado: _frecuencia == frecuencia,
                      onTap: () => setState(() => _frecuencia = frecuencia),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => _aceptar(_fecha),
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
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            texto,
            maxLines: 1,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: seleccionado ? Colors.white : primario,
            ),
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
