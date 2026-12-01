import 'package:flutter_test/flutter_test.dart';
import 'package:tino/data/database/app_database.dart';
import 'package:tino/data/repositories/categorias_repository.dart';
import 'package:tino/data/repositories/movimientos_repository.dart';

import 'ayudantes.dart';

/// Categoría propuesta al abrir la calculadora desde un aviso de Apple Pay
/// con el comercio como nota y sin categoría.
void main() {
  setUpAll(prepararTests);

  late AppDatabase db;
  late MovimientosRepository repo;
  late Map<String, Categoria> cat;

  setUp(() async {
    db = baseDatosDePrueba();
    repo = MovimientosRepository(db);
    cat = {for (final c in await db.select(db.categorias).get()) c.nombre: c};
  });

  Future<void> gasto(String categoria, String nota, DateTime fecha) => apuntar(
    db,
    TipoMovimiento.gasto,
    1000,
    categoriaId: cat[categoria]!.id,
    nota: nota,
    fecha: fecha,
  );

  test('coincidencia sin mayúsculas, tildes ni espacios a los lados', () async {
    await gasto('Comida/Súper', 'Mercadona', DateTime(2026, 11, 2));
    expect(
      await repo.categoriaSugeridaParaNota('Mercadona'),
      cat['Comida/Súper']!.id,
    );
    expect(
      await repo.categoriaSugeridaParaNota(' MERCADONÁ '),
      cat['Comida/Súper']!.id,
    );
    // "á" escrita como "a" + acento suelto.
    expect(
      await repo.categoriaSugeridaParaNota('Mercadoná'),
      cat['Comida/Súper']!.id,
    );
  });

  test('sin coincidencia: sin categoría', () async {
    await gasto('Comida/Súper', 'Mercadona', DateTime(2026, 11, 2));
    expect(await repo.categoriaSugeridaParaNota('Lidl'), isNull);
    // Tiene que ser la nota entera, no un trozo.
    expect(await repo.categoriaSugeridaParaNota('Merca'), isNull);
    expect(await repo.categoriaSugeridaParaNota('   '), isNull);
  });

  test('la más reciente gana', () async {
    await gasto('Ocio', 'Amazon', DateTime(2026, 10, 1));
    await gasto('Ropa', 'Amazon', DateTime(2026, 11, 20));
    await gasto('Regalos', 'Amazon', DateTime(2026, 11, 5));
    expect(await repo.categoriaSugeridaParaNota('amazon'), cat['Ropa']!.id);
    // El mismo día, la apuntada después.
    await gasto('Ocio', 'Amazon', DateTime(2026, 11, 20));
    expect(await repo.categoriaSugeridaParaNota('amazon'), cat['Ocio']!.id);
  });

  test('si la categoría del más reciente está archivada, ninguna', () async {
    await gasto('Comida/Súper', 'El Corte Inglés', DateTime(2026, 10, 1));
    await gasto('Regalos', 'El Corte Inglés', DateTime(2026, 11, 1));
    await CategoriasRepository(db).archivar(cat['Regalos']!);
    expect(await repo.categoriaSugeridaParaNota('El Corte Inglés'), isNull);
  });

  test('solo cuentan los gastos', () async {
    await apuntar(
      db,
      TipoMovimiento.ingreso,
      5000,
      categoriaId: cat['Nómina']!.id,
      nota: 'Mercadona',
      fecha: DateTime(2026, 11, 30),
    );
    expect(await repo.categoriaSugeridaParaNota('Mercadona'), isNull);
    await gasto('Comida/Súper', 'Mercadona', DateTime(2026, 11, 1));
    expect(
      await repo.categoriaSugeridaParaNota('Mercadona'),
      cat['Comida/Súper']!.id,
    );
  });
}
