import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/paleta.dart';
import '../../core/theme/colores_tino.dart';
import '../../core/utils/dinero.dart';
import '../../core/utils/texto.dart';
import '../../data/database/app_database.dart';
import '../../providers/datos_providers.dart';
import '../../providers/periodo_providers.dart';
import 'widgets/formulario.dart';
import 'widgets/selector_color.dart';
import 'widgets/selector_icono.dart';

/// Crear una cuenta ([cuentaId] nulo) o editar una existente.
class EditarCuentaScreen extends ConsumerStatefulWidget {
  const EditarCuentaScreen({super.key, this.cuentaId});

  final int? cuentaId;

  @override
  ConsumerState<EditarCuentaScreen> createState() => _EditarCuentaScreenState();
}

class _EditarCuentaScreenState extends ConsumerState<EditarCuentaScreen> {
  final _nombre = TextEditingController();
  final _saldo = TextEditingController();
  String _icono = 'cartera';
  int _color = Paleta.azul;
  bool _incluida = true;

  /// La cuenta tal como está guardada (null si es nueva).
  Cuenta? _original;
  String? _errorNombre;
  String? _errorSaldo;

  bool get _esNueva => widget.cuentaId == null;

  @override
  void initState() {
    super.initState();
    // Repinta al escribir para que la vista previa muestre el nombre.
    _nombre.addListener(() => setState(() {}));
    if (!_esNueva) _cargar();
  }

  @override
  void dispose() {
    _nombre.dispose();
    _saldo.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final c = await ref
        .read(cuentasRepositoryProvider)
        .obtener(widget.cuentaId!);
    if (c == null || !mounted) return;
    setState(() {
      _original = c;
      _nombre.text = c.nombre;
      _saldo.text = c.saldoInicial == 0
          ? ''
          : importeParaEditar(c.saldoInicial);
      _icono = c.icono;
      _color = c.color;
      _incluida = c.incluidaEnTotal;
    });
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    final saldo = _saldo.text.trim().isEmpty ? 0 : parsearImporte(_saldo.text);

    // Dos cuentas con el mismo nombre serían imposibles de distinguir.
    final otras = [
      ...?ref.read(cuentasProvider).value,
      ...?ref.read(cuentasArchivadasProvider).value,
    ].where((c) => c.id != widget.cuentaId);
    final repetido = otras.any(
      (c) => normalizarTexto(c.nombre) == normalizarTexto(nombre),
    );

    setState(() {
      _errorNombre = nombre.isEmpty
          ? 'Ponle un nombre'
          : (repetido ? 'Ya tienes una cuenta con ese nombre' : null);
      _errorSaldo = saldo == null ? 'Escribe un importe, como 1.250,00' : null;
    });
    if (_errorNombre != null || saldo == null) {
      HapticFeedback.heavyImpact();
      return;
    }

    final repositorio = ref.read(cuentasRepositoryProvider);
    final original = _original;
    if (original == null) {
      await repositorio.crear(
        CuentasCompanion.insert(
          nombre: nombre,
          icono: _icono,
          color: _color,
          saldoInicial: Value(saldo),
          incluidaEnTotal: Value(_incluida),
        ),
      );
    } else {
      await repositorio.guardar(
        original.copyWith(
          nombre: nombre,
          icono: _icono,
          color: _color,
          saldoInicial: saldo,
          incluidaEnTotal: _incluida,
        ),
      );
    }
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    _avisar(original == null ? 'Cuenta creada' : 'Cambios guardados');
    context.pop();
  }

  Future<void> _alternarArchivo() async {
    final original = _original;
    if (original == null) return;
    final repositorio = ref.read(cuentasRepositoryProvider);
    final archivar = !original.archivada;

    if (archivar) {
      final activas = ref.read(cuentasProvider).value ?? const [];
      if (activas.length <= 1) {
        _avisar('Necesitas al menos una cuenta activa');
        return;
      }
      // Si la pantalla principal estaba filtrando por esta cuenta, vuelve
      // a "Todas" (si no, filtraría por una cuenta que ya no se ve).
      if (ref.read(cuentaFiltroProvider) == original.id) {
        ref.read(cuentaFiltroProvider.notifier).seleccionar(null);
      }
    }
    await repositorio.archivar(original.id, archivada: archivar);
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    _avisar(
      archivar ? 'Cuenta archivada' : 'Cuenta recuperada',
      deshacer: () => repositorio.archivar(original.id, archivada: !archivar),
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
        title: Text(_esNueva ? 'Nueva cuenta' : 'Editar cuenta'),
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
            textoVacio: 'Nueva cuenta',
          ),
          SeccionFormulario(
            titulo: 'Nombre',
            child: TextField(
              controller: _nombre,
              autofocus: _esNueva,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: decoracionCampo(
                context,
                pista: 'Por ejemplo, Hucha',
                error: _errorNombre,
              ),
            ),
          ),
          SeccionFormulario(
            titulo: 'Saldo inicial',
            ayuda:
                'Lo que había en la cuenta antes de apuntar nada en TINO. '
                'Puede ser negativo (una tarjeta de crédito, por ejemplo).',
            child: TextField(
              controller: _saldo,
              // signed: true hace que iOS muestre el teclado con el signo −.
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              decoration: decoracionCampo(
                context,
                pista: '0,00',
                sufijo: '€',
                error: _errorSaldo,
              ),
            ),
          ),
          SeccionFormulario(
            titulo: 'Saldo total',
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sumar en el saldo total'),
              subtitle: Text(
                'Desactívalo para una hucha o una cuenta que no quieras contar.',
                style: TextStyle(color: colores.textoSuave),
              ),
              value: _incluida,
              onChanged: (valor) => setState(() => _incluida = valor),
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
          if (original != null)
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
                  original.archivada ? 'Recuperar cuenta' : 'Archivar cuenta',
                ),
              ),
            ),
          if (original != null && !original.archivada)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(
                'Al archivarla deja de aparecer al apuntar, pero sus '
                'movimientos se conservan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: colores.textoSuave),
              ),
            ),
        ],
      ),
    );
  }
}
