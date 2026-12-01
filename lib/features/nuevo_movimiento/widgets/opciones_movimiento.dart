import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/enlaces.dart' show largoMaximoNota;
import '../../../core/theme/colores_tino.dart';
import '../../../widgets/pulsable.dart';

/// Botón redondeado con icono y texto (cuenta, fecha…).
class ChipOpcion extends StatelessWidget {
  const ChipOpcion({
    super.key,
    required this.icono,
    required this.texto,
    required this.onTap,
    this.colorIcono,
    this.anchoMaximoTexto = 96,
    this.etiqueta,
  });

  final IconData icono;
  final String texto;
  final VoidCallback onTap;
  final Color? colorIcono;

  /// Los textos largos se cortan con "…" para no empujar al resto.
  final double anchoMaximoTexto;

  /// Descripción para VoiceOver ("Cuenta: ABANCA").
  final String? etiqueta;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Semantics(
      button: true,
      label: etiqueta ?? texto,
      excludeSemantics: true,
      child: Pulsable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colores.tarjeta,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colores.borde),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, size: 18, color: colorIcono ?? colores.textoSuave),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: anchoMaximoTexto),
                child: Text(
                  texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Campo de una línea para la nota opcional.
class CampoNota extends StatelessWidget {
  const CampoNota({super.key, required this.controller, required this.foco});

  final TextEditingController controller;
  final FocusNode foco;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: colores.borde),
    );
    return TextField(
      controller: controller,
      focusNode: foco,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(largoMaximoNota)],
      // Tocar fuera del campo cierra el teclado del sistema.
      onTapOutside: (_) => foco.unfocus(),
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Nota',
        hintStyle: TextStyle(color: colores.textoSuave),
        prefixIcon: Icon(Icons.edit_note_rounded, color: colores.textoSuave),
        prefixIconConstraints: const BoxConstraints(minWidth: 38),
        filled: true,
        fillColor: colores.tarjeta,
        // Poco margen a la izquierda: el icono ya separa el texto del borde.
        contentPadding: const EdgeInsets.fromLTRB(0, 13, 12, 13),
        border: borde,
        enabledBorder: borde,
        focusedBorder: borde.copyWith(
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
