import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/colores_tino.dart';
import '../../core/utils/dinero.dart';
import '../../core/utils/fechas.dart';
import '../../data/database/app_database.dart';
import '../../data/models/recurrente_detalle.dart';
import '../../data/models/repeticion.dart';
import '../../providers/recurrentes_providers.dart';
import '../gestion/widgets/formulario.dart';

/// Lista de movimientos recurrentes: activos, pausados y terminados, con
/// lo que suponen al mes.
class RecurrentesScreen extends ConsumerWidget {
  const RecurrentesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = context.colores;
    final todos = ref.watch(recurrentesProvider).value;

    final activos = <RecurrenteDetalle>[];
    final pausados = <RecurrenteDetalle>[];
    final terminados = <RecurrenteDetalle>[];
    for (final d in todos ?? const <RecurrenteDetalle>[]) {
      if (d.recurrente.terminado) {
        terminados.add(d);
      } else if (d.recurrente.activo) {
        activos.add(d);
      } else {
        pausados.add(d);
      }
    }

    Widget seccion(String titulo, List<RecurrenteDetalle> lista) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TituloSeccion(titulo),
        for (final d in lista)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilaRecurrente(
              detalle: d,
              onTap: () => context.push('/recurrentes/${d.recurrente.id}'),
            ),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurrentes'),
        actions: [
          IconButton(
            tooltip: 'Nuevo recurrente',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/recurrentes/nuevo'),
          ),
        ],
      ),
      body: todos == null
          ? const Center(child: CircularProgressIndicator.adaptive())
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                if (todos.isEmpty)
                  _SinRecurrentes(
                    onCrear: () => context.push('/recurrentes/nuevo'),
                  )
                else
                  _ResumenMensual(activos: activos),
                if (activos.isNotEmpty) seccion('Activos', activos),
                if (pausados.isNotEmpty) seccion('Pausados', pausados),
                if (terminados.isNotEmpty) seccion('Terminados', terminados),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                  child: Text(
                    'Al abrir TINO se apuntan solos los que toquen ese día '
                    '(y los que se hayan quedado atrás). Luego te los '
                    'enseña para que puedas cambiarlos o saltarlos.',
                    style: TextStyle(fontSize: 13, color: colores.textoSuave),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Lo que suman al mes los recurrentes activos (aproximado).
class _ResumenMensual extends StatelessWidget {
  const _ResumenMensual({required this.activos});

  final List<RecurrenteDetalle> activos;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    var ingresos = 0;
    var gastos = 0;
    for (final d in activos) {
      final alMes = d.recurrente.repeticion.alMes(d.recurrente.importe);
      switch (d.tipo) {
        case TipoMovimiento.ingreso:
          ingresos += alMes;
        case TipoMovimiento.gasto:
          gastos += alMes;
        case TipoMovimiento.transferencia:
          break;
      }
    }

    Widget dato(String etiqueta, int centimos, Color color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: TextStyle(fontSize: 13, color: colores.textoSuave),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatearImporte(centimos, conSigno: true),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colores.tarjeta,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AL MES, MÁS O MENOS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: colores.textoSuave,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                dato('Entra', ingresos, colores.ingreso),
                const SizedBox(width: 12),
                dato('Sale', -gastos, colores.gasto),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Una fila de recurrente: icono, nombre, cada cuánto y la próxima vez.
class FilaRecurrente extends StatelessWidget {
  const FilaRecurrente({super.key, required this.detalle, required this.onTap});

  final RecurrenteDetalle detalle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final r = detalle.recurrente;
    final categoria = detalle.categoria;
    final (color, importe) = switch (detalle.tipo) {
      TipoMovimiento.gasto => (colores.gasto, -r.importe),
      TipoMovimiento.ingreso => (colores.ingreso, r.importe),
      TipoMovimiento.transferencia => (colores.transferencia, r.importe),
    };
    final cuando = r.terminado
        ? 'Terminado'
        : (r.activo
              ? 'Próxima: ${etiquetaDiaCorta(r.proximaFecha).toLowerCase()}'
              : 'En pausa');

    return Opacity(
      opacity: r.activo && !r.terminado ? 1 : 0.6,
      child: FilaGestion(
        icono: categoria?.icono ?? 'transferencia',
        color: categoria != null
            ? Color(categoria.color)
            : colores.transferencia,
        nombre: detalle.titulo,
        detalle: '${r.repeticion.texto} · $cuando',
        trailing: Text(
          formatearImporte(
            importe,
            conSigno: detalle.tipo != TipoMovimiento.transferencia,
          ),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _SinRecurrentes extends StatelessWidget {
  const _SinRecurrentes({required this.onCrear});

  final VoidCallback onCrear;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(Icons.event_repeat_rounded, size: 40, color: colores.textoSuave),
          const SizedBox(height: 10),
          Text(
            'Apunta lo que se repite: la nómina, Spotify, el alquiler, '
            'pasar dinero al ahorro…',
            textAlign: TextAlign.center,
            style: TextStyle(color: colores.textoSuave),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onCrear,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Añadir recurrente'),
          ),
        ],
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
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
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
