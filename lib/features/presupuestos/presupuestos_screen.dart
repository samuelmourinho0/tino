import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/colores_tino.dart';
import '../../core/utils/dinero.dart';
import '../../core/utils/fechas.dart';
import '../../data/models/estado_presupuestos.dart';
import '../../providers/presupuestos_providers.dart';
import '../../widgets/importe_animado.dart';
import '../../widgets/progreso_presupuesto.dart';
import 'widgets/iconos_presupuesto.dart';

/// Presupuestos del mes: el global arriba y debajo los de categoría, cada
/// uno con lo que llevas gastado. Tocar uno lo edita.
class PresupuestosScreen extends ConsumerWidget {
  const PresupuestosScreen({super.key, this.mes});

  /// Día 1 del mes que se muestra. Por defecto, el actual.
  final DateTime? mes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = context.colores;
    final ahora = DateTime.now();
    final mesVisto = mes ?? DateTime(ahora.year, ahora.month);
    final resumen = ref.watch(resumenPresupuestosProvider(mesVisto));

    // Días que quedan contando hoy (solo en el mes actual).
    final esMesActual =
        mesVisto.year == ahora.year && mesVisto.month == ahora.month;
    final diasRestantes = esMesActual
        ? diasDelMes(ahora.year, ahora.month) - ahora.day + 1
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Presupuestos'),
        actions: [
          IconButton(
            tooltip: 'Nuevo presupuesto',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/presupuestos/nuevo'),
          ),
        ],
      ),
      body: resumen == null
          ? const Center(child: CircularProgressIndicator.adaptive())
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                _CabeceraMes(mes: mesVisto, diasRestantes: diasRestantes),
                const SizedBox(height: 12),
                _TarjetaGlobal(
                  estado: resumen.global,
                  diasRestantes: diasRestantes,
                ),
                if (resumen.global != null &&
                    resumen.sumaCategorias > resumen.global!.limite)
                  _Nota(
                    icono: Icons.info_outline_rounded,
                    texto:
                        'Tus presupuestos por categoría suman '
                        '${formatearImporte(resumen.sumaCategorias)}, más '
                        'que el global.',
                  ),
                const _TituloSeccion('Por categoría'),
                if (resumen.categorias.isEmpty)
                  _SinPresupuestos(
                    onCrear: () => context.push('/presupuestos/nuevo'),
                  )
                else ...[
                  for (final estado in resumen.categorias)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _FilaPresupuesto(
                        estado: estado,
                        onTap: () => context.push(
                          '/presupuestos/${estado.presupuestoId}',
                        ),
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => context.push('/presupuestos/nuevo'),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Añadir presupuesto'),
                    ),
                  ),
                ],
                const _Nota(
                  icono: Icons.restart_alt_rounded,
                  texto:
                      'Cada mes empieza de cero: lo que sobra no pasa al '
                      'siguiente. TINO te avisa al llegar al 80 % y al '
                      'pasarte.',
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Cuentan los gastos de todas tus cuentas.',
                    style: TextStyle(fontSize: 13, color: colores.textoSuave),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CabeceraMes extends StatelessWidget {
  const _CabeceraMes({required this.mes, required this.diasRestantes});

  final DateTime mes;
  final int? diasRestantes;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final dias = diasRestantes;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              capitalizar(DateFormat('MMMM y', 'es_ES').format(mes)),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (dias != null)
            Text(
              dias == 1 ? 'Último día' : 'Quedan $dias días',
              style: TextStyle(color: colores.textoSuave),
            ),
        ],
      ),
    );
  }
}

/// Tarjeta grande del presupuesto global (o invitación a crearlo).
class _TarjetaGlobal extends StatelessWidget {
  const _TarjetaGlobal({required this.estado, required this.diasRestantes});

  final EstadoPresupuesto? estado;
  final int? diasRestantes;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final e = estado;
    void editar() => context.push('/presupuestos/global');

    if (e == null) {
      return Material(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: editar,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const IconosPresupuesto(categorias: []),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Límite para todo el mes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Opcional. Cuenta todos tus gastos.',
                        style: TextStyle(
                          fontSize: 13,
                          color: colores.textoSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.add_circle_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final color = colorNivel(context, e.nivel);
    final pasado = e.nivel == NivelPresupuesto.superado;
    final dias = diasRestantes;
    return Semantics(
      button: true,
      label:
          'Presupuesto global: ${pasado ? 'te has pasado' : 'te quedan'} '
          '${formatearImporte(e.restante.abs())} de '
          '${formatearImporte(e.limite)}. Editar',
      excludeSemantics: true,
      child: Material(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: editar,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'GLOBAL',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: colores.textoSuave,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.edit_rounded,
                      size: 18,
                      color: colores.textoSuave,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  pasado ? 'Te has pasado' : 'Te quedan',
                  style: TextStyle(color: colores.textoSuave),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ImporteAnimado(
                    e.restante.abs(),
                    estilo: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                BarraPresupuesto(estado: e, alto: 10),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Gastado ${formatearImporte(e.gastado)} de '
                        '${formatearImporte(e.limite)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: colores.textoSuave,
                        ),
                      ),
                    ),
                    Text(
                      '${e.porcentaje} %',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
                if (dias != null && e.restante > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Puedes gastar ${formatearImporte(e.restante ~/ dias)} '
                    'al día hasta fin de mes',
                    style: TextStyle(fontSize: 13, color: colores.textoSuave),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilaPresupuesto extends StatelessWidget {
  const _FilaPresupuesto({required this.estado, required this.onTap});

  final EstadoPresupuesto estado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final e = estado;
    final color = colorNivel(context, e.nivel);
    final pasado = e.nivel == NivelPresupuesto.superado;
    final restante = pasado
        ? 'Te pasas ${formatearImporte(-e.restante)}'
        : 'Quedan ${formatearImporte(e.restante)}';

    return Semantics(
      button: true,
      label: '${e.nombre}: $restante de ${formatearImporte(e.limite)}. Editar',
      excludeSemantics: true,
      child: Material(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconosPresupuesto(categorias: e.categorias, tamano: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        e.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (e.nivel != NivelPresupuesto.bien) ...[
                      Icon(iconoNivel(e.nivel), size: 16, color: color),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      restante,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                BarraPresupuesto(estado: e),
                const SizedBox(height: 6),
                Text(
                  '${formatearImporte(e.gastado)} de '
                  '${formatearImporte(e.limite)}',
                  style: TextStyle(fontSize: 13, color: colores.textoSuave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SinPresupuestos extends StatelessWidget {
  const _SinPresupuestos({required this.onCrear});

  final VoidCallback onCrear;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(Icons.donut_large_rounded, size: 40, color: colores.textoSuave),
          const SizedBox(height: 10),
          Text(
            'Ponle un límite a lo que más se te va: comida, ocio, ropa…',
            textAlign: TextAlign.center,
            style: TextStyle(color: colores.textoSuave),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onCrear,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Añadir presupuesto'),
          ),
        ],
      ),
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18, color: colores.textoSuave),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(fontSize: 13, color: colores.textoSuave),
            ),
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
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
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
