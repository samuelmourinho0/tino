import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colores_tino.dart';
import '../../core/utils/dinero.dart';
import '../../data/database/app_database.dart';
import '../../providers/datos_providers.dart';
import 'widgets/formulario.dart';

/// Lista de cuentas: saldo de cada una, reordenar arrastrando, crear,
/// editar y recuperar las archivadas.
class CuentasScreen extends ConsumerStatefulWidget {
  const CuentasScreen({super.key});

  @override
  ConsumerState<CuentasScreen> createState() => _CuentasScreenState();
}

class _CuentasScreenState extends ConsumerState<CuentasScreen> {
  /// Orden provisional justo después de arrastrar. La lista tiene que
  /// cambiar en ese mismo instante (si no, la fila "salta" a su sitio
  /// anterior), y la base de datos tarda unos milisegundos en confirmar.
  List<Cuenta>? _ordenLocal;

  /// Con `onReorderItem`, [hasta] ya es la posición final (Flutter descuenta
  /// la fila que se quita), así que basta con sacarla y meterla ahí.
  void _reordenar(List<Cuenta> cuentas, int desde, int hasta) {
    final nueva = [...cuentas];
    nueva.insert(hasta, nueva.removeAt(desde));
    HapticFeedback.selectionClick();
    setState(() => _ordenLocal = nueva);
    ref.read(cuentasRepositoryProvider).reordenar([
      for (final c in nueva) c.id,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    // Cuando llegan los datos nuevos de la base de datos, el orden
    // provisional ya no hace falta.
    ref.listen(cuentasProvider, (anterior, siguiente) => _ordenLocal = null);
    final cuentas = _ordenLocal ?? ref.watch(cuentasProvider).value ?? const [];
    final archivadas = ref.watch(cuentasArchivadasProvider).value ?? const [];
    final saldos = ref.watch(saldosCuentasProvider).value ?? const {};
    final total = cuentas
        .where((c) => c.incluidaEnTotal)
        .fold(0, (suma, c) => suma + (saldos[c.id] ?? 0));

    Widget saldo(Cuenta c) {
      final valor = saldos[c.id] ?? c.saldoInicial;
      return Text(
        formatearImporte(valor),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: valor < 0 ? colores.gasto : null,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuentas'),
        actions: [
          IconButton(
            tooltip: 'Nueva cuenta',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/cuentas/nueva'),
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
        onReorderItem: (desde, hasta) => _reordenar(cuentas, desde, hasta),
        header: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colores.tarjeta,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Text(
                      'Saldo total',
                      style: TextStyle(color: colores.textoSuave),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            formatearImporte(total),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: total < 0 ? colores.gasto : null,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  'Toca una cuenta para editarla. Arrástrala desde ⠿ para '
                  'cambiar el orden.',
                  style: TextStyle(fontSize: 13, color: colores.textoSuave),
                ),
              ),
            ],
          ),
        ),
        itemCount: cuentas.length,
        itemBuilder: (context, i) {
          final c = cuentas[i];
          return Padding(
            key: ValueKey(c.id),
            padding: const EdgeInsets.only(bottom: 8),
            child: FilaGestion(
              icono: c.icono,
              color: Color(c.color),
              nombre: c.nombre,
              detalle: c.incluidaEnTotal ? null : 'No suma en el saldo total',
              trailing: saldo(c),
              indiceReordenar: i,
              onTap: () => context.push('/cuentas/${c.id}'),
            ),
          );
        },
        footer: archivadas.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _TituloSeccion('Archivadas'),
                  for (final c in archivadas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FilaGestion(
                        icono: c.icono,
                        color: Color(c.color),
                        nombre: c.nombre,
                        trailing: TextButton(
                          onPressed: () => ref
                              .read(cuentasRepositoryProvider)
                              .archivar(c.id, archivada: false),
                          child: const Text('Recuperar'),
                        ),
                        onTap: () => context.push('/cuentas/${c.id}'),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        texto.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: context.colores.textoSuave,
        ),
      ),
    );
  }
}
