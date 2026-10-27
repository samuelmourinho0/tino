import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/periodo_providers.dart';
import '../../../widgets/marca_tino.dart';

/// Parte superior: logotipo y periodo que se está viendo.
///
/// En la fase 2 se convertirá en el selector de cuenta y de periodo.
class CabeceraInicio extends ConsumerWidget {
  const CabeceraInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodo = ref.watch(periodoProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        children: [
          const SizedBox(
            height: 40,
            child: Center(child: MarcaTino(tamano: 19)),
          ),
          SizedBox(
            height: 34,
            child: Center(
              // Al cambiar de periodo, el título se funde con el nuevo.
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  periodo.titulo(),
                  key: ValueKey(periodo),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
