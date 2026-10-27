import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../core/utils/calculadora.dart';
import '../../../widgets/pulsable.dart';

/// Teclado numérico con operaciones. Ocupa todo el espacio que le den: las
/// teclas se estiran o encogen según el tamaño de la pantalla.
///
///   7  8  9  ÷
///   4  5  6  ×
///   1  2  3  −
///   ,  0  ⌫  +
class TecladoCalculadora extends StatelessWidget {
  const TecladoCalculadora({
    super.key,
    required this.colorAcento,
    required this.onDigito,
    required this.onComa,
    required this.onOperador,
    required this.onBorrar,
    required this.onLimpiar,
  });

  /// Color de las teclas de operación (rojo en gastos, verde en ingresos).
  final Color colorAcento;
  final ValueChanged<String> onDigito;
  final VoidCallback onComa;
  final ValueChanged<Operador> onOperador;
  final VoidCallback onBorrar;

  /// Mantener pulsado ⌫ borra todo.
  final VoidCallback onLimpiar;

  @override
  Widget build(BuildContext context) {
    Widget digito(String d) =>
        _Tecla(etiqueta: d, onTap: () => onDigito(d), child: _TextoTecla(d));
    Widget operador(Operador op) => _Tecla(
      etiqueta: switch (op) {
        Operador.sumar => 'más',
        Operador.restar => 'menos',
        Operador.multiplicar => 'por',
        Operador.dividir => 'entre',
      },
      fondo: colorAcento.withValues(alpha: 0.13),
      onTap: () => onOperador(op),
      child: _TextoTecla(op.simbolo, color: colorAcento),
    );

    final filas = [
      [digito('7'), digito('8'), digito('9'), operador(Operador.dividir)],
      [digito('4'), digito('5'), digito('6'), operador(Operador.multiplicar)],
      [digito('1'), digito('2'), digito('3'), operador(Operador.restar)],
      [
        _Tecla(etiqueta: 'coma', onTap: onComa, child: const _TextoTecla(',')),
        digito('0'),
        _Tecla(
          etiqueta: 'borrar',
          onTap: onBorrar,
          onLongPress: onLimpiar,
          child: const Icon(Icons.backspace_outlined, size: 24),
        ),
        operador(Operador.sumar),
      ],
    ];

    return Column(
      children: [
        for (final fila in filas)
          Expanded(
            child: Row(
              children: [
                for (final tecla in fila)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: tecla,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tecla extends StatelessWidget {
  const _Tecla({
    required this.etiqueta,
    required this.onTap,
    required this.child,
    this.onLongPress,
    this.fondo,
  });

  /// Texto para VoiceOver.
  final String etiqueta;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Color? fondo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: etiqueta,
      excludeSemantics: true,
      child: Pulsable(
        escala: 0.9,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        onLongPress: onLongPress == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onLongPress!();
              },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fondo ?? context.colores.tarjeta,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _TextoTecla extends StatelessWidget {
  const _TextoTecla(this.texto, {this.color});

  final String texto;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // FittedBox: si la tecla es muy pequeña, el texto se reduce en vez de
    // cortarse.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}
