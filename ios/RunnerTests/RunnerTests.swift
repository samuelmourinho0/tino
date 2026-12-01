import Flutter
import UIKit
import XCTest

@testable import Runner

/// Funciones puras de los avisos de Apple Pay (ios/Runner/AppDelegate.swift).
class RunnerTests: XCTestCase {

  private let nbsp = "\u{00A0}"

  private func leer(_ texto: String) -> ImportePago.Leido? { ImportePago.leer(texto) }
  private func euros(_ centimos: Int) -> ImportePago.Leido {
    ImportePago.Leido(centimos: centimos, divisa: nil)
  }

  // MARK: - Leer el importe

  func testFormatosEnEuros() {
    XCTAssertEqual(leer("12,50 €"), euros(1250))
    XCTAssertEqual(leer("€12.50"), euros(1250))
    XCTAssertEqual(leer("1.234,56 €"), euros(123_456))
    XCTAssertEqual(leer("1,234.56 €"), euros(123_456))
    XCTAssertEqual(leer("12 €"), euros(1200))
    XCTAssertEqual(leer("12.5"), euros(1250))
    XCTAssertEqual(leer("12,5"), euros(1250))
    XCTAssertEqual(leer("0,99 €"), euros(99))
    XCTAssertEqual(leer("1.234.567,89 €"), euros(123_456_789))
    XCTAssertEqual(leer("12,50 EUR"), euros(1250))
  }

  func testEspaciosNoSeparables() {
    XCTAssertEqual(leer("12,50\u{00A0}€"), euros(1250))
    XCTAssertEqual(leer("12,50\u{202F}€"), euros(1250))
    XCTAssertEqual(leer("1\u{202F}234,56\u{00A0}€"), euros(123_456))
    XCTAssertEqual(leer("  12,50 €  "), euros(1250))
  }

  func testSeparadorDeMilesSinDecimales() {
    // Tres cifras tras el último separador: son miles, no decimales.
    XCTAssertEqual(leer("1.234 €"), euros(123_400))
    XCTAssertEqual(leer("1,234"), euros(123_400))
  }

  func testNegativos() {
    XCTAssertEqual(leer("-12,50 €"), euros(-1250))
    XCTAssertEqual(leer("−12,50 €"), euros(-1250))
    XCTAssertEqual(leer("€-12.50"), euros(-1250))
  }

  func testOtrasDivisas() {
    XCTAssertEqual(leer("$12.50"), ImportePago.Leido(centimos: 1250, divisa: "USD"))
    XCTAssertEqual(leer("12,50 USD"), ImportePago.Leido(centimos: 1250, divisa: "USD"))
    XCTAssertEqual(leer("US$12.50"), ImportePago.Leido(centimos: 1250, divisa: "USD"))
    XCTAssertEqual(leer("£1,234.56"), ImportePago.Leido(centimos: 123_456, divisa: "GBP"))
    XCTAssertEqual(leer("12,50 chf"), ImportePago.Leido(centimos: 1250, divisa: "CHF"))
  }

  func testVacioYBasura() {
    XCTAssertNil(leer(""))
    XCTAssertNil(leer("   "))
    XCTAssertNil(leer("abc"))
    XCTAssertNil(leer("€"))
    XCTAssertNil(leer("12 euros y pico"))
    XCTAssertNil(leer("1234567890123,00"))  // demasiado grande
  }

  // MARK: - Formato

  func testFormatoComoDart() {
    XCTAssertEqual(FormatoEuros.formatear(1250), "12,50\(nbsp)€")
    XCTAssertEqual(FormatoEuros.formatear(123_456), "1.234,56\(nbsp)€")
    XCTAssertEqual(FormatoEuros.formatear(5), "0,05\(nbsp)€")
    XCTAssertEqual(FormatoEuros.formatear(100_000_000), "1.000.000,00\(nbsp)€")
    XCTAssertEqual(FormatoEuros.formatear(-1250), "−12,50\(nbsp)€")
    XCTAssertEqual(FormatoEuros.formatear(1250, simbolo: "USD"), "12,50\(nbsp)USD")
  }

  // MARK: - Contenido del aviso

  func testAvisoEnEuros() {
    let aviso = AvisoPago.contenido(importe: "12,50 €", comercio: " Mercadona ", cuenta: "ABANCA")
    XCTAssertEqual(aviso.titulo, "Has gastado 12,50\(nbsp)€ en Mercadona")
    XCTAssertEqual(aviso.cuerpo, "¿En qué categoría? Toca para apuntarlo.")
    XCTAssertEqual(aviso.enlace, "tino://nuevo?importe=12.50&nota=Mercadona&cuenta=ABANCA")
  }

  func testAvisoSinComercioNiCuenta() {
    let aviso = AvisoPago.contenido(importe: "1.234,56 €", comercio: "  ", cuenta: nil)
    XCTAssertEqual(aviso.titulo, "Has gastado 1.234,56\(nbsp)€ con Apple Pay")
    XCTAssertEqual(aviso.enlace, "tino://nuevo?importe=1234.56")
  }

  func testAvisoCodificaLaNota() {
    let aviso = AvisoPago.contenido(importe: "3 €", comercio: "Café & Té +1", cuenta: "Mi cuenta")
    XCTAssertEqual(
      aviso.enlace,
      "tino://nuevo?importe=3.00&nota=Caf%C3%A9%20%26%20T%C3%A9%20%2B1&cuenta=Mi%20cuenta")
  }

  func testAvisoEnOtraDivisa() {
    let aviso = AvisoPago.contenido(importe: "$12.50", comercio: "Starbucks", cuenta: "Revolut")
    XCTAssertEqual(aviso.titulo, "Has gastado 12,50\(nbsp)USD en Starbucks")
    // Sin importe: TINO solo trabaja en euros.
    XCTAssertEqual(
      aviso.enlace,
      "tino://nuevo?nota=Starbucks%20%2812%2C50%C2%A0USD%29&cuenta=Revolut")
  }

  func testImporteRaroDaUnAvisoGenerico() {
    for importe in ["", "abc", "0,00 €", "-12,50 €"] {
      let aviso = AvisoPago.contenido(importe: importe, comercio: "Mercadona", cuenta: "ABANCA")
      XCTAssertEqual(aviso.titulo, "Nuevo pago con Apple Pay en Mercadona", importe)
      XCTAssertEqual(aviso.enlace, "tino://nuevo?nota=Mercadona&cuenta=ABANCA", importe)
    }
    let sinNada = AvisoPago.contenido(importe: "abc", comercio: nil, cuenta: nil)
    XCTAssertEqual(sinNada.titulo, "Nuevo pago con Apple Pay")
    XCTAssertEqual(sinNada.enlace, "tino://nuevo")
  }

  func testAvisoDePrueba() {
    let aviso = AvisoPago.contenido(
      importe: "12,50 €", comercio: "Mercadona", cuenta: nil, prueba: true)
    XCTAssertEqual(aviso.titulo, "Has gastado 12,50\(nbsp)€ en Mercadona (prueba)")
    XCTAssertEqual(aviso.enlace, "tino://nuevo?importe=12.50&nota=Mercadona")
  }

  func testEnlaceDeUnaNotificacion() {
    XCTAssertEqual(AvisoPago.enlace(de: ["tino_url": "tino://nuevo"]), "tino://nuevo")
    XCTAssertNil(AvisoPago.enlace(de: ["aps": ["alert": "Otra cosa"]]))
  }
}
