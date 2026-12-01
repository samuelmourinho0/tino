import AppIntents
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Avisos de Apple Pay: TINO decide cómo se enseñan con la app abierta
    // y qué pasa al tocarlos. FlutterAppDelegate ya es delegado de
    // notificaciones (las reparte entre los plugins); las que no son de
    // TINO se le siguen pasando con super.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    CanalAvisos.compartido.conectar(engineBridge.applicationRegistrar.messenger())
  }

  // MARK: - Notificaciones (UNUserNotificationCenterDelegate)

  /// Con TINO abierto, los avisos de pago también se enseñan (banner y sonido).
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler:
      @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    guard AvisoPago.enlace(de: notification.request.content.userInfo) != nil else {
      super.userNotificationCenter(
        center, willPresent: notification, withCompletionHandler: completionHandler)
      return
    }
    completionHandler([.banner, .list, .sound])
  }

  /// Al tocar un aviso de pago, su enlace tino://nuevo… va a Dart.
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let peticion = response.notification.request
    guard let enlace = AvisoPago.enlace(de: peticion.content.userInfo) else {
      super.userNotificationCenter(
        center, didReceive: response, withCompletionHandler: completionHandler)
      return
    }
    if response.actionIdentifier == UNNotificationDefaultActionIdentifier {
      CanalAvisos.compartido.alTocar(id: peticion.identifier, enlace: enlace)
    }
    completionHandler()
  }
}

// MARK: - Avisos de Apple Pay: canal con Dart ("tino/avisos")

/// Puente entre Swift y Dart para los avisos de Apple Pay.
///
/// Arranque en frío: al tocar el aviso con TINO cerrado, iOS avisa a Swift
/// antes de que Dart esté listo. El aviso se guarda en [pendiente] y Dart
/// lo pide con "obtenerPendiente" cuando la base de datos está lista y los
/// recurrentes al día. Esa llamada también marca a Dart como listo: desde
/// entonces los avisos tocados se mandan directamente con "abrirAviso".
/// Cada aviso se entrega una sola vez.
final class CanalAvisos {
  static let compartido = CanalAvisos()

  private var canal: FlutterMethodChannel?
  private var dartListo = false
  private var pendiente: [String: String]?

  func conectar(_ mensajero: FlutterBinaryMessenger) {
    // Un motor de Flutter nuevo: su Dart aún no ha pedido nada.
    dartListo = false
    let canal = FlutterMethodChannel(name: "tino/avisos", binaryMessenger: mensajero)
    canal.setMethodCallHandler { [weak self] llamada, resultado in
      self?.responder(llamada, resultado)
    }
    self.canal = canal
  }

  func alTocar(id: String, enlace: String) {
    let aviso = ["id": id, "url": enlace]
    DispatchQueue.main.async {
      if self.dartListo, let canal = self.canal {
        canal.invokeMethod("abrirAviso", arguments: aviso)
      } else {
        self.pendiente = aviso
      }
    }
  }

  private func responder(_ llamada: FlutterMethodCall, _ resultado: @escaping FlutterResult) {
    switch llamada.method {
    case "obtenerPendiente":
      dartListo = true
      resultado(pendiente)
      pendiente = nil
    case "estadoPermiso":
      Task { @MainActor in resultado(await ProgramadorAvisos.estadoPermiso()) }
    case "pedirPermiso":
      Task { @MainActor in
        _ = try? await UNUserNotificationCenter.current()
          .requestAuthorization(options: [.alert, .sound])
        resultado(await ProgramadorAvisos.estadoPermiso())
      }
    case "abrirAjustes":
      let texto: String
      if #available(iOS 16.0, *) {
        texto = UIApplication.openNotificationSettingsURLString
      } else {
        texto = UIApplication.openSettingsURLString
      }
      if let url = URL(string: texto) { UIApplication.shared.open(url) }
      resultado(nil)
    case "probarAviso":
      // El mismo código que la acción de Atajos, a los 5 segundos para
      // que dé tiempo a salir de la app.
      Task { @MainActor in
        guard await ProgramadorAvisos.permitido() else {
          resultado(false)
          return
        }
        let aviso = AvisoPago.contenido(
          importe: "12,50 €", comercio: "Mercadona", cuenta: nil, prueba: true)
        do {
          try await ProgramadorAvisos.programar(aviso, enSegundos: 5)
          resultado(true)
        } catch {
          resultado(false)
        }
      }
    default:
      resultado(FlutterMethodNotImplemented)
    }
  }
}

// MARK: - Avisos de Apple Pay: programar la notificación

enum ProgramadorAvisos {
  /// "sinDecidir", "activado" o "denegado", como lo espera Dart.
  static func estadoPermiso() async -> String {
    switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
    case .notDetermined: return "sinDecidir"
    case .denied: return "denegado"
    default: return "activado"  // authorized, provisional, ephemeral
    }
  }

  static func permitido() async -> Bool {
    await estadoPermiso() == "activado"
  }

  /// Programa el aviso al momento o, con [enSegundos], un poco después.
  static func programar(_ aviso: ContenidoAviso, enSegundos: TimeInterval? = nil) async throws {
    let contenido = UNMutableNotificationContent()
    contenido.title = aviso.titulo
    contenido.body = aviso.cuerpo
    contenido.sound = .default
    contenido.userInfo = [AvisoPago.claveEnlace: aviso.enlace]
    let disparador = enSegundos.map {
      UNTimeIntervalNotificationTrigger(timeInterval: $0, repeats: false)
    }
    // Un identificador por pago: dos pagos iguales son dos avisos.
    let peticion = UNNotificationRequest(
      identifier: "tino-pago-\(UUID().uuidString)", content: contenido, trigger: disparador)
    try await UNUserNotificationCenter.current().add(peticion)
  }
}

// MARK: - Avisos de Apple Pay: acción de Atajos

/// «Avisar de un pago»: la ejecuta la automatización «Transacción» de
/// Atajos al pagar con Apple Pay. No abre TINO ni toca la base de datos:
/// solo programa el aviso. iOS lanza TINO en segundo plano para ejecutarla
/// (sin pantalla, así que Flutter no llega a arrancar).
@available(iOS 16.0, *)
struct AvisarDePagoIntent: AppIntent {
  static var title: LocalizedStringResource = "Avisar de un pago"
  static var description = IntentDescription(
    "Te manda un aviso de TINO con el importe y el comercio para que apuntes el gasto. No abre la app ni guarda nada.",
    searchKeywords: ["TINO", "Apple Pay", "pago", "gasto", "transacción"])
  static var openAppWhenRun: Bool = false

  @Parameter(title: "Importe", description: "El importe del pago, por ejemplo «12,50 €».")
  var importe: String

  @Parameter(title: "Comercio", description: "Dónde has pagado. Se usa como nota.")
  var comercio: String?

  @Parameter(
    title: "Cuenta", description: "Nombre de la cuenta en TINO, por ejemplo «ABANCA».")
  var cuenta: String?

  static var parameterSummary: some ParameterSummary {
    Summary("Avisar de pago de \(\.$importe) en \(\.$comercio)") {
      \.$cuenta
    }
  }

  func perform() async throws -> some IntentResult {
    // Sin permiso, el aviso no se vería: mejor decirlo que fallar en
    // silencio. (Un importe raro nunca es un error: da un aviso genérico.)
    guard await ProgramadorAvisos.permitido() else { throw ErrorAvisoPago.sinPermiso }
    try await ProgramadorAvisos.programar(
      AvisoPago.contenido(importe: importe, comercio: comercio, cuenta: cuenta))
    return .result()
  }
}

@available(iOS 16.0, *)
enum ErrorAvisoPago: Error, CustomLocalizedStringResourceConvertible {
  case sinPermiso

  var localizedStringResource: LocalizedStringResource {
    "Activa las notificaciones de TINO en ☰ → Avisos de Apple Pay"
  }
}

// MARK: - Avisos de Apple Pay: funciones puras (probadas en RunnerTests)

/// Lo que dice un aviso y el enlace que abre al tocarlo.
struct ContenidoAviso: Equatable {
  let titulo: String
  let cuerpo: String
  let enlace: String
}

enum AvisoPago {
  /// Clave de userInfo donde va el enlace tino://nuevo…
  static let claveEnlace = "tino_url"
  static let cuerpo = "¿En qué categoría? Toca para apuntarlo."

  /// El enlace de un aviso de TINO, o nil si la notificación no es suya.
  static func enlace(de userInfo: [AnyHashable: Any]) -> String? {
    userInfo[claveEnlace] as? String
  }

  /// Título y enlace del aviso de un pago.
  ///
  /// - En euros: «Has gastado 12,50 € en Mercadona» → importe, nota y cuenta.
  /// - En otra divisa: «Has gastado 12,50 USD en X» → sin importe (TINO solo
  ///   trabaja en euros) y con nota «X (12,50 USD)».
  /// - Importe que no se entiende, cero o negativo (una devolución):
  ///   «Nuevo pago con Apple Pay en X» → solo nota y cuenta.
  static func contenido(
    importe: String, comercio: String?, cuenta: String?, prueba: Bool = false
  ) -> ContenidoAviso {
    let comercio = limpio(comercio)
    let cuenta = limpio(cuenta)
    var titulo: String
    var parametros: [(String, String)] = []

    if let leido = ImportePago.leer(importe), leido.centimos > 0 {
      let lugar = comercio.map { " en \($0)" } ?? " con Apple Pay"
      if let divisa = leido.divisa {
        let texto = FormatoEuros.formatear(leido.centimos, simbolo: divisa)
        titulo = "Has gastado \(texto)\(lugar)"
        parametros.append(("nota", comercio.map { "\($0) (\(texto))" } ?? texto))
      } else {
        titulo = "Has gastado \(FormatoEuros.formatear(leido.centimos))\(lugar)"
        parametros.append(("importe", importeParaEnlace(leido.centimos)))
        if let comercio { parametros.append(("nota", comercio)) }
      }
    } else {
      titulo = "Nuevo pago con Apple Pay" + (comercio.map { " en \($0)" } ?? "")
      if let comercio { parametros.append(("nota", comercio)) }
    }
    if let cuenta { parametros.append(("cuenta", cuenta)) }
    if prueba { titulo += " (prueba)" }
    return ContenidoAviso(titulo: titulo, cuerpo: cuerpo, enlace: construirEnlace(parametros))
  }

  /// 1250 → "12.50" (punto decimal, como lo lee enlaces.dart).
  static func importeParaEnlace(_ centimos: Int) -> String {
    "\(centimos / 100)." + String(format: "%02d", centimos % 100)
  }

  static func construirEnlace(_ parametros: [(String, String)]) -> String {
    guard !parametros.isEmpty else { return "tino://nuevo" }
    return "tino://nuevo?"
      + parametros.map { "\($0.0)=\(codificar($0.1))" }.joined(separator: "&")
  }

  /// Solo letras y cifras ASCII y "-._~" quedan tal cual; todo lo demás
  /// (espacios, tildes, "&", "+", "=", "/", emojis…) va con %XX en UTF-8.
  /// No se usa URLComponents porque deja "+" sin codificar y Dart lo
  /// leería como un espacio.
  private static let caracteresSinCodificar = CharacterSet(
    charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

  static func codificar(_ texto: String) -> String {
    texto.addingPercentEncoding(withAllowedCharacters: caracteresSinCodificar) ?? ""
  }

  /// Sin espacios a los lados; vacío → nil.
  private static func limpio(_ texto: String?) -> String? {
    guard let texto = texto?.trimmingCharacters(in: .whitespacesAndNewlines),
      !texto.isEmpty
    else { return nil }
    return texto
  }
}

/// Lee el importe que manda Atajos como texto: "12,50 €", "€12.50",
/// "1.234,56 €", "1,234.56 €", "12 €", "12.5", "-12,50 €"…
enum ImportePago {
  struct Leido: Equatable {
    /// Céntimos, con signo (negativo en una devolución).
    let centimos: Int
    /// nil = euros. Si no, el código de la divisa ("USD", "GBP"…).
    let divisa: String?
  }

  /// Sin usar Double: el último separador (coma o punto) seguido de 1 o 2
  /// cifras al final es el decimal; los demás separadores son de miles.
  /// nil si no hay cifras o lo que acompaña al número no es una divisa.
  static func leer(_ texto: String) -> Leido? {
    var numero = ""  // cifras y separadores
    var resto = ""  // lo que no es número: la divisa
    var negativo = false
    for c in texto {
      if c.isWhitespace || c == "+" {
        continue  // también los espacios no separables (U+00A0, U+202F)
      } else if ("0"..."9").contains(c) || c == "," || c == "." {
        numero.append(c)
      } else if c == "'" || c == "’" {
        continue  // separador de miles suizo: 1'234.50
      } else if c == "-" || c == "−" || c == "–" {
        negativo = true
      } else {
        resto.append(c)
      }
    }
    guard numero.contains(where: \.isNumber), let divisa = leerDivisa(resto) else { return nil }

    var entero = numero
    var decimales = ""
    if let ultimo = numero.lastIndex(where: { $0 == "," || $0 == "." }) {
      let despues = numero[numero.index(after: ultimo)...]
      if (1...2).contains(despues.count) {
        decimales = String(despues)
        entero = String(numero[..<ultimo])
      }
    }
    entero.removeAll { $0 == "," || $0 == "." }
    if entero.isEmpty { entero = "0" }
    guard entero.count <= 12, let euros = Int(entero),
      let centimos = Int(decimales.padding(toLength: 2, withPad: "0", startingAt: 0))
    else { return nil }
    let total = euros * 100 + centimos
    return Leido(centimos: negativo ? -total : total, divisa: divisa.codigo)
  }

  /// Envoltorio para distinguir "es euro" (codigo nil) de "no es divisa" (nil).
  struct Divisa { let codigo: String? }

  private static let simbolos: [String: String] = [
    "$": "USD", "US$": "USD", "£": "GBP", "¥": "JPY", "₹": "INR", "₩": "KRW",
    "R$": "BRL", "CA$": "CAD", "A$": "AUD", "MX$": "MXN", "₺": "TRY", "ZŁ": "PLN",
  ]

  private static func leerDivisa(_ texto: String) -> Divisa? {
    let t = texto.uppercased()
    if ["", "€", "EUR", "EURO", "EUROS"].contains(t) { return Divisa(codigo: nil) }
    if let codigo = simbolos[t] { return Divisa(codigo: codigo) }
    if t.count == 3, t.allSatisfy({ ("A"..."Z").contains($0) }) { return Divisa(codigo: t) }
    let esSimbolo = t.unicodeScalars.contains { $0.properties.generalCategory == .currencySymbol }
    if esSimbolo, t.count <= 4 { return Divisa(codigo: t) }
    return nil
  }
}

/// Mismo formato que formatearImporte de Dart (lib/core/utils/dinero.dart):
/// punto de miles siempre, coma decimal y un espacio no separable antes
/// del símbolo: 123456 → "1.234,56 €". NumberFormatter de es_ES no pone el
/// punto en números de cuatro cifras ("1234,56 €"), por eso no se usa.
enum FormatoEuros {
  static func formatear(_ centimos: Int, simbolo: String = "€") -> String {
    let valor = centimos.magnitude
    let euros = agruparMiles(String(valor / 100))
    let decimales = String(format: "%02d", Int(valor % 100))
    let signo = centimos < 0 ? "−" : ""
    return "\(signo)\(euros),\(decimales)\u{00A0}\(simbolo)"
  }

  /// "1234567" → "1.234.567".
  static func agruparMiles(_ digitos: String) -> String {
    var resultado = ""
    for (i, cifra) in digitos.enumerated() {
      if i > 0 && (digitos.count - i) % 3 == 0 { resultado.append(".") }
      resultado.append(cifra)
    }
    return resultado
  }
}
