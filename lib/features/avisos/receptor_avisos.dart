import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/avisos_pago.dart';
import '../../core/router.dart';
import '../../providers/recurrentes_providers.dart';

/// Recibe los avisos de Apple Pay que se tocan y abre su enlace
/// tino://nuevo… por el mismo camino que un enlace normal (el redirect del
/// router con `rutaParaEnlace`).
///
/// Dos casos:
/// - App cerrada: Swift guarda el aviso y aquí se pide al arrancar, cuando
///   la base de datos está lista y los recurrentes al día.
/// - App abierta (o en segundo plano): Swift llama a "abrirAviso".
///
/// Va envolviendo toda la app; no pinta nada propio.
class ReceptorAvisos extends ConsumerStatefulWidget {
  const ReceptorAvisos({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReceptorAvisos> createState() => _ReceptorAvisosState();
}

class _ReceptorAvisosState extends ConsumerState<ReceptorAvisos> {
  /// Ids de los avisos ya abiertos. Swift ya entrega cada uno una sola
  /// vez; esto es una segunda red por si acaso. Se mira el id y no la URL
  /// porque dos pagos iguales (mismo importe y comercio) son dos avisos.
  final _abiertos = <String>{};

  @override
  void initState() {
    super.initState();
    AvisosPago.canal.setMethodCallHandler(_alRecibir);
    _abrirPendiente();
  }

  @override
  void dispose() {
    AvisosPago.canal.setMethodCallHandler(null);
    super.dispose();
  }

  Future<void> _abrirPendiente() async {
    await ref.read(primeraGeneracionProvider).future;
    if (!mounted) return;
    // Pedirlo también le dice a Swift que Dart ya está listo: a partir de
    // ahora los avisos tocados llegan por "abrirAviso".
    final pendiente = await AvisosPago.obtenerPendiente();
    if (pendiente != null && mounted) _abrir(pendiente);
  }

  Future<Object?> _alRecibir(MethodCall llamada) async {
    if (llamada.method != 'abrirAviso') {
      throw MissingPluginException('tino/avisos: ${llamada.method}');
    }
    final aviso = AvisosPago.leerAviso(llamada.arguments);
    if (aviso == null) return false;
    await ref.read(primeraGeneracionProvider).future;
    if (!mounted) return false;
    _abrir(aviso);
    return true;
  }

  void _abrir(AvisoTocado aviso) {
    if (!_abiertos.add(aviso.id)) return;
    // Igual que cuando iOS abre un enlace tino://: go() pasa por el
    // redirect, que lo convierte en /nuevo?… encima de la principal (o
    // respeta la calculadora si ya estás apuntando algo).
    appRouter.go(aviso.url);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
