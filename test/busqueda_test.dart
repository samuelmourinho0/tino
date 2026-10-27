import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/models/busqueda.dart';
import 'package:tino/data/models/movimiento_detalle.dart';

void main() {
  const abanca = Cuenta(
    id: 1,
    nombre: 'ABANCA',
    icono: 'banco',
    color: 0,
    saldoInicial: 0,
    divisa: 'EUR',
    incluidaEnTotal: true,
    archivada: false,
    orden: 0,
  );
  const comida = Categoria(
    id: 1,
    nombre: 'Comida/Súper',
    icono: 'carrito',
    color: 0,
    tipo: TipoCategoria.gasto,
    orden: 0,
    archivada: false,
  );

  MovimientoDetalle gasto(int id, int importe, String nota) =>
      MovimientoDetalle(
        movimiento: Movimiento(
          id: id,
          tipo: TipoMovimiento.gasto,
          importe: importe,
          cuentaId: 1,
          categoriaId: 1,
          fecha: DateTime(2026, 10, 1),
          nota: nota,
          creadoEn: DateTime(2026, 10, 1),
        ),
        cuenta: abanca,
        categoria: comida,
      );

  final movimientos = [
    gasto(1, 1240, 'Mercadona'),
    gasto(2, 123456, 'Portátil'),
    gasto(3, 350, ''),
  ];

  List<int> buscar(String consulta) => filtrarMovimientos(
    movimientos,
    consulta,
  ).map((m) => m.movimiento.id).toList();

  test('sin texto devuelve todo', () {
    expect(buscar('  '), [1, 2, 3]);
  });

  test('por nota, sin importar mayúsculas ni tildes', () {
    expect(buscar('MERCADONA'), [1]);
    expect(buscar('portatil'), [2]);
  });

  test('por categoría y cuenta', () {
    expect(buscar('super'), [1, 2, 3]);
    expect(buscar('abanca'), [1, 2, 3]);
  });

  test('por importe, con o sin separador de miles', () {
    expect(buscar('12,40'), [1]);
    expect(buscar('1.234'), [2]);
    expect(buscar('1234,56'), [2]);
  });

  test('varias palabras: tienen que estar todas', () {
    expect(buscar('mercadona 12'), [1]);
    expect(buscar('mercadona portátil'), isEmpty);
  });
}
