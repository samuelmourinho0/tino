import 'package:flutter/material.dart';

import '../../../core/theme/colores_tino.dart';
import '../../../widgets/icono_circular.dart';

/// Bloque de un formulario: un título pequeño y su contenido en una
/// tarjeta.
class SeccionFormulario extends StatelessWidget {
  const SeccionFormulario({
    super.key,
    required this.titulo,
    required this.child,
    this.ayuda,
    this.error,
  });

  final String titulo;
  final String? ayuda;

  /// Si hay error, se muestra en rojo en lugar de la ayuda.
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              titulo.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: colores.textoSuave,
              ),
            ),
          ),
          // Material (y no Container) para que los ListTile e interruptores
          // de dentro pinten su resaltado al pulsarlos.
          Material(
            color: colores.tarjeta,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Padding(padding: const EdgeInsets.all(14), child: child),
          ),
          if ((error ?? ayuda) case final texto?)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(
                texto,
                style: TextStyle(
                  fontSize: 13,
                  color: error != null ? colores.gasto : colores.textoSuave,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Icono grande con el color y el nombre, para ver el resultado mientras
/// se edita.
class VistaPrevia extends StatelessWidget {
  const VistaPrevia({
    super.key,
    required this.icono,
    required this.color,
    required this.nombre,
    required this.textoVacio,
  });

  final String icono;
  final Color color;
  final String nombre;

  /// Lo que se ve mientras el nombre está vacío ("Nueva cuenta").
  final String textoVacio;

  @override
  Widget build(BuildContext context) {
    final vacio = nombre.trim().isEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          IconoCircular(icono: icono, color: color, tamano: 72, relleno: true),
          const SizedBox(height: 10),
          Text(
            vacio ? textoVacio : nombre.trim(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: vacio ? context.colores.textoSuave : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Estilo común de los campos de texto de los formularios.
InputDecoration decoracionCampo(
  BuildContext context, {
  String? pista,
  String? error,
  String? sufijo,
}) {
  final colores = context.colores;
  final borde = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: colores.borde),
  );
  return InputDecoration(
    hintText: pista,
    // Más apagado que el texto real para que no parezca un valor escrito.
    hintStyle: TextStyle(color: colores.textoSuave.withValues(alpha: 0.6)),
    errorText: error,
    suffixText: sufijo,
    filled: true,
    fillColor: colores.fondo,
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: borde,
    enabledBorder: borde,
    focusedBorder: borde.copyWith(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.primary,
        width: 1.5,
      ),
    ),
  );
}

/// Fila de una lista de gestión (cuentas o categorías) con asa para
/// reordenar a la derecha.
class FilaGestion extends StatelessWidget {
  const FilaGestion({
    super.key,
    required this.icono,
    required this.color,
    required this.nombre,
    required this.onTap,
    this.detalle,
    this.trailing,
    this.indiceReordenar,
  });

  final String icono;
  final Color color;
  final String nombre;
  final String? detalle;
  final Widget? trailing;
  final VoidCallback onTap;

  /// Posición en la lista reordenable. Si es null no se muestra el asa.
  final int? indiceReordenar;

  @override
  Widget build(BuildContext context) {
    final colores = context.colores;
    return Material(
      color: colores.tarjeta,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              8,
              indiceReordenar == null ? 14 : 4,
              8,
            ),
            child: Row(
              children: [
                IconoCircular(icono: icono, color: color, tamano: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (detalle != null)
                        Text(
                          detalle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: colores.textoSuave,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                if (indiceReordenar != null)
                  // Arrastrar desde el asa mueve la fila. Se envuelve en un
                  // área de 44 pt para que sea fácil de coger.
                  ReorderableDragStartListener(
                    index: indiceReordenar!,
                    child: Semantics(
                      label: 'Reordenar $nombre',
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          color: colores.textoSuave,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Decoración de la fila mientras se arrastra: se eleva con una sombra.
Widget decorarArrastre(Widget child, int index, Animation<double> animacion) {
  return AnimatedBuilder(
    animation: animacion,
    builder: (context, hijo) => Material(
      color: Colors.transparent,
      elevation: 8 * Curves.easeOut.transform(animacion.value),
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(16),
      child: hijo,
    ),
    child: child,
  );
}
