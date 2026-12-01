import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/recurrentes_providers.dart';

/// Apunta los movimientos recurrentes que tocan al abrir la app y cada vez
/// que vuelve a primer plano (por si la dejaste abierta de un día para
/// otro).
///
/// Va envolviendo toda la app; no pinta nada propio.
class GeneradorRecurrentes extends ConsumerStatefulWidget {
  const GeneradorRecurrentes({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<GeneradorRecurrentes> createState() =>
      _GeneradorRecurrentesState();
}

/// WidgetsBindingObserver permite enterarse de cuándo la app pasa a
/// segundo plano y vuelve (didChangeAppLifecycleState).
class _GeneradorRecurrentesState extends ConsumerState<GeneradorRecurrentes>
    with WidgetsBindingObserver {
  bool _generando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _generar();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _generar();
  }

  Future<void> _generar() async {
    if (_generando) return;
    _generando = true;
    try {
      // Los ids apuntados quedan guardados "por revisar"; la pantalla
      // principal los enseña en cuanto está a la vista.
      await ref.read(recurrentesRepositoryProvider).generarPendientes();
    } catch (error) {
      // Si algo falla, se reintenta la próxima vez que se abra la app.
      debugPrint('No se pudieron generar los recurrentes: $error');
    } finally {
      _generando = false;
      // La primera vez, avisa de que los recurrentes ya están al día.
      if (mounted) {
        final primera = ref.read(primeraGeneracionProvider);
        if (!primera.isCompleted) primera.complete();
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
