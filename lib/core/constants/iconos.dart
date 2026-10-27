import 'package:flutter/material.dart';

/// Catálogo de iconos que se pueden asignar a categorías y cuentas.
///
/// En la base de datos se guarda la CLAVE (p. ej. 'carrito'), no el
/// `IconData`. Así, si algún día cambiamos el dibujo de un icono, basta con
/// tocarlo aquí. Además, Flutter solo incluye en la app los iconos que se
/// usan de forma constante, y este mapa lo permite.
const Map<String, IconData> catalogoIconos = {
  // Comida y compras
  'carrito': Icons.shopping_cart_rounded,
  'restaurante': Icons.restaurant_rounded,
  'cafe': Icons.local_cafe_rounded,
  'bar': Icons.local_bar_rounded,
  'comida_rapida': Icons.fastfood_rounded,
  'bolsa': Icons.shopping_bag_rounded,
  // Ocio
  'fiesta': Icons.celebration_rounded,
  'juegos': Icons.sports_esports_rounded,
  'cine': Icons.movie_rounded,
  'musica': Icons.music_note_rounded,
  'deporte': Icons.fitness_center_rounded,
  'viaje': Icons.flight_rounded,
  'playa': Icons.beach_access_rounded,
  'libro': Icons.menu_book_rounded,
  // Transporte
  'bus': Icons.directions_bus_rounded,
  'coche': Icons.directions_car_rounded,
  'gasolina': Icons.local_gas_station_rounded,
  'tren': Icons.train_rounded,
  'bici': Icons.pedal_bike_rounded,
  'taxi': Icons.local_taxi_rounded,
  // Casa
  'casa': Icons.home_rounded,
  'luz': Icons.lightbulb_rounded,
  'agua': Icons.water_drop_rounded,
  'wifi': Icons.wifi_rounded,
  'movil': Icons.smartphone_rounded,
  'limpieza': Icons.cleaning_services_rounded,
  'mascota': Icons.pets_rounded,
  // Suscripciones
  'suscripcion': Icons.subscriptions_rounded,
  'nube': Icons.cloud_rounded,
  'renovar': Icons.autorenew_rounded,
  // Personal
  'ropa': Icons.checkroom_rounded,
  'belleza': Icons.spa_rounded,
  'estudios': Icons.school_rounded,
  'salud': Icons.medical_services_rounded,
  'farmacia': Icons.local_pharmacy_rounded,
  'corazon': Icons.favorite_rounded,
  'regalo': Icons.card_giftcard_rounded,
  'bebe': Icons.child_friendly_rounded,
  // Dinero
  'trabajo': Icons.work_rounded,
  'familia': Icons.family_restroom_rounded,
  'hucha': Icons.savings_rounded,
  'banco': Icons.account_balance_rounded,
  'tarjeta': Icons.credit_card_rounded,
  'efectivo': Icons.payments_rounded,
  'cartera': Icons.account_balance_wallet_rounded,
  'inversion': Icons.trending_up_rounded,
  'impuestos': Icons.receipt_long_rounded,
  'transferencia': Icons.swap_horiz_rounded,
  // Otros
  'otros': Icons.category_rounded,
  'estrella': Icons.star_rounded,
};

/// Devuelve el icono de una clave, o uno genérico si la clave no existe.
IconData iconoDe(String clave) =>
    catalogoIconos[clave] ?? Icons.category_rounded;
