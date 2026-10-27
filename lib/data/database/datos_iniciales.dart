import 'package:drift/drift.dart';

import '../../core/constants/paleta.dart';
import 'app_database.dart';

/// Cuentas y categorías con las que arranca TINO la primera vez.
Future<void> insertarDatosIniciales(AppDatabase db) async {
  // Un batch agrupa todas las inserciones en una sola transacción: es más
  // rápido y, si algo falla, no se queda a medias.
  await db.batch((batch) {
    batch.insertAll(db.cuentas, [
      _cuenta('ABANCA', 'banco', Paleta.celeste, 0),
      _cuenta('Revolut', 'tarjeta', Paleta.violeta, 1),
      _cuenta('Efectivo', 'efectivo', Paleta.verde, 2),
    ]);

    const gastos = [
      ('Comida/Súper', 'carrito', Paleta.naranja),
      ('Ocio', 'fiesta', Paleta.violeta),
      ('Transporte', 'bus', Paleta.azul),
      ('Casa', 'casa', Paleta.ambar),
      ('Suscripciones', 'suscripcion', Paleta.rosa),
      ('Ropa', 'ropa', Paleta.turquesa),
      ('Estudios', 'estudios', Paleta.indigo),
      ('Salud', 'salud', Paleta.rojo),
      ('Regalos', 'regalo', Paleta.fucsia),
      ('Otros', 'otros', Paleta.pizarra),
    ];
    const ingresos = [
      ('Nómina', 'trabajo', Paleta.verde),
      ('Padres', 'familia', Paleta.cian),
      ('Otros ingresos', 'hucha', Paleta.lima),
    ];

    batch.insertAll(db.categorias, [
      for (final (i, (nombre, icono, color)) in gastos.indexed)
        _categoria(nombre, icono, color, TipoCategoria.gasto, i),
      for (final (i, (nombre, icono, color)) in ingresos.indexed)
        _categoria(nombre, icono, color, TipoCategoria.ingreso, i),
    ]);
  });
}

CuentasCompanion _cuenta(String nombre, String icono, int color, int orden) =>
    CuentasCompanion.insert(
      nombre: nombre,
      icono: icono,
      color: color,
      orden: Value(orden),
    );

CategoriasCompanion _categoria(
  String nombre,
  String icono,
  int color,
  TipoCategoria tipo,
  int orden,
) => CategoriasCompanion.insert(
  nombre: nombre,
  icono: icono,
  color: color,
  tipo: tipo,
  orden: Value(orden),
);
