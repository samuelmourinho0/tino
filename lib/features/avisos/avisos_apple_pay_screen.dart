import 'package:flutter/material.dart';

import '../../core/avisos_pago.dart';
import '../../core/theme/colores_tino.dart';

/// ☰ → Avisos de Apple Pay: permiso de notificaciones, un aviso de prueba
/// y los pasos para crear la automatización en la app Atajos.
class AvisosApplePayScreen extends StatefulWidget {
  const AvisosApplePayScreen({super.key});

  @override
  State<AvisosApplePayScreen> createState() => _AvisosApplePayScreenState();
}

class _AvisosApplePayScreenState extends State<AvisosApplePayScreen> {
  /// Null mientras se pregunta a iOS.
  PermisoAvisos? _permiso;

  /// Al volver de Ajustes el permiso puede haber cambiado: se vuelve a
  /// mirar cada vez que la app pasa a primer plano.
  late final AppLifecycleListener _ciclo = AppLifecycleListener(
    onResume: _leerPermiso,
  );

  @override
  void initState() {
    super.initState();
    _ciclo; // se crea ya (es late) para empezar a escuchar
    _leerPermiso();
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  Future<void> _leerPermiso() async {
    final permiso = await AvisosPago.estadoPermiso();
    if (mounted) setState(() => _permiso = permiso);
  }

  /// Sin decidir: iOS pregunta. Denegado: iOS ya no vuelve a preguntar,
  /// así que se abren los ajustes de TINO.
  Future<void> _activar() async {
    if (_permiso == PermisoAvisos.denegado) {
      await AvisosPago.abrirAjustes();
      return;
    }
    final permiso = await AvisosPago.pedirPermiso();
    if (mounted) setState(() => _permiso = permiso);
  }

  Future<void> _probar() async {
    final mensajero = ScaffoldMessenger.of(context);
    final programado = await AvisosPago.probarAviso();
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(
            programado
                ? 'Aviso de prueba en 5 segundos. Sal de TINO para verlo '
                      'como en un pago de verdad.'
                : 'No se pudo programar: activa antes las notificaciones.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final permiso = _permiso;
    return Scaffold(
      appBar: AppBar(title: const Text('Avisos de Apple Pay')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            'Cuando pagas con Apple Pay, TINO te manda un aviso con el '
            'importe y el comercio. Tócalo, elige la categoría y guarda. '
            'Nunca se apunta nada solo.',
            style: TextStyle(color: colores.textoSuave, height: 1.35),
          ),
          const SizedBox(height: 16),
          _Tarjeta(
            children: [
              _EstadoPermiso(permiso: permiso),
              if (permiso == PermisoAvisos.denegado) ...[
                const SizedBox(height: 8),
                Text(
                  'Las desactivaste en Ajustes. El botón te lleva a los '
                  'ajustes de TINO para activarlas.',
                  style: TextStyle(color: colores.textoSuave, height: 1.3),
                ),
              ],
              const SizedBox(height: 16),
              if (permiso != PermisoAvisos.activado) ...[
                FilledButton.icon(
                  style: _estiloBoton,
                  onPressed: permiso == null ? null : _activar,
                  icon: const Icon(Icons.notifications_active_rounded),
                  label: const Text('Activar notificaciones'),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                style: _estiloBoton,
                onPressed: _probar,
                icon: const Icon(Icons.send_rounded),
                label: const Text('Probar aviso'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _Tarjeta(
            children: [
              _Titulo('Crear la automatización'),
              SizedBox(height: 12),
              _Paso(1, 'Abre la app Atajos → Automatización → «+».'),
              _Paso(2, 'Elige «Transacción» y marca tu tarjeta.'),
              _Paso(3, 'Marca «Ejecutar inmediatamente» y sigue.'),
              _Paso(
                4,
                'Añade la acción «Avisar de un pago» de TINO (búscala '
                'escribiendo «TINO»).',
              ),
              _Paso(
                5,
                'Importe: «Importe» de la entrada del atajo. Comercio: '
                '«Comercio». Cuenta: el nombre de la cuenta en TINO, por '
                'ejemplo «ABANCA».',
              ),
              SizedBox(height: 4),
              _Nota(
                'Solo funciona al pagar con Apple Pay: los pagos con la '
                'tarjeta física no avisan.',
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Botones de 48 pt de alto y a todo el ancho: fáciles de tocar.
  static final _estiloBoton = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colores.tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
  );
}

/// "Notificaciones: Activadas", con un icono del color del estado.
class _EstadoPermiso extends StatelessWidget {
  const _EstadoPermiso({required this.permiso});

  final PermisoAvisos? permiso;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final (icono, color, texto) = switch (permiso) {
      null => (
        Icons.hourglass_empty_rounded,
        colores.textoSuave,
        'Comprobando…',
      ),
      PermisoAvisos.sinDecidir => (
        Icons.notifications_none_rounded,
        colores.aviso,
        'Sin decidir',
      ),
      PermisoAvisos.activado => (
        Icons.notifications_active_rounded,
        colores.ingreso,
        'Activadas',
      ),
      PermisoAvisos.denegado => (
        Icons.notifications_off_rounded,
        colores.gasto,
        'Denegadas',
      ),
      PermisoAvisos.noDisponible => (
        Icons.notifications_off_rounded,
        colores.textoSuave,
        'No disponibles',
      ),
    };
    return Semantics(
      label: 'Notificaciones: $texto',
      excludeSemantics: true,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Titulo('Notificaciones'),
                Text(
                  texto,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Un paso numerado de la automatización.
class _Paso extends StatelessWidget {
  const _Paso(this.numero, this.texto);

  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final primario = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primario.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$numero',
              style: TextStyle(
                color: primario,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: const TextStyle(height: 1.35))),
        ],
      ),
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 18, color: colores.textoSuave),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(color: colores.textoSuave, height: 1.3),
          ),
        ),
      ],
    );
  }
}
