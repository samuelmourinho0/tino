/// Colores disponibles para categorías y cuentas (ARGB).
///
/// Están elegidos para verse bien tanto en modo claro como en oscuro.
abstract final class Paleta {
  static const naranja = 0xFFF97316;
  static const ambar = 0xFFF5A524;
  static const lima = 0xFF84CC16;
  static const verde = 0xFF22C55E;
  static const turquesa = 0xFF14B8A6;
  static const cian = 0xFF06B6D4;
  static const celeste = 0xFF0EA5E9;
  static const azul = 0xFF3B82F6;
  static const indigo = 0xFF6366F1;
  static const violeta = 0xFF8B5CF6;
  static const fucsia = 0xFFD946EF;
  static const rosa = 0xFFEC4899;
  static const rojo = 0xFFEF4444;
  static const marron = 0xFFB07A4F;
  static const pizarra = 0xFF64748B;

  /// Nombres para VoiceOver.
  static const nombres = {
    naranja: 'Naranja',
    ambar: 'Ámbar',
    lima: 'Lima',
    verde: 'Verde',
    turquesa: 'Turquesa',
    cian: 'Cian',
    celeste: 'Celeste',
    azul: 'Azul',
    indigo: 'Índigo',
    violeta: 'Violeta',
    fucsia: 'Fucsia',
    rosa: 'Rosa',
    rojo: 'Rojo',
    marron: 'Marrón',
    pizarra: 'Gris',
  };

  static const todos = [
    naranja,
    ambar,
    lima,
    verde,
    turquesa,
    cian,
    celeste,
    azul,
    indigo,
    violeta,
    fucsia,
    rosa,
    rojo,
    marron,
    pizarra,
  ];
}
