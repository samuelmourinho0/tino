# TINO

**App personal de control de gastos para iPhone.** Pensada para apuntar a
mano y en segundos: tocas una categoría, escribes el importe y listo. Todo
se guarda en local, en el propio iPhone: no hay cuentas, servidores ni
conexión con bancos.

Hecha con Flutter (solo iOS), con una parte nativa en Swift para la
integración con Atajos y las notificaciones.

<table>
  <tr>
    <th>Pantalla principal</th>
    <th>Calculadora</th>
    <th>Estadísticas</th>
    <th>Presupuestos</th>
  </tr>
  <tr>
    <td><img src="docs/capturas/inicio_claro.png" width="200" alt="Pantalla principal con el anillo de gastos por categoría"></td>
    <td><img src="docs/capturas/calculadora_claro.png" width="200" alt="Calculadora para apuntar un gasto"></td>
    <td><img src="docs/capturas/estadisticas_claro.png" width="200" alt="Estadísticas del mes comparadas con el anterior"></td>
    <td><img src="docs/capturas/presupuestos_claro.png" width="200" alt="Presupuestos por categoría con su progreso"></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/inicio_oscuro.png" width="200" alt="Pantalla principal en modo oscuro"></td>
    <td><img src="docs/capturas/calculadora_oscuro.png" width="200" alt="Calculadora en modo oscuro"></td>
    <td><img src="docs/capturas/estadisticas_oscuro.png" width="200" alt="Estadísticas en modo oscuro"></td>
    <td><img src="docs/capturas/presupuestos_oscuro.png" width="200" alt="Presupuestos en modo oscuro"></td>
  </tr>
</table>

<sub>Capturas en un iPhone 13 mini (simulador) con datos de ejemplo
inventados.</sub>

## Funcionalidades

**Apuntar rápido**
- **Anillo de gastos por categorías** en la pantalla principal: tocar un
  icono abre la calculadora con esa categoría ya elegida.
- **Calculadora** propia con operaciones (+ − × ÷), nota, fecha y cuenta. Un
  gasto se apunta en un toque después de escribir el importe.
- **Entrada rápida desde fuera de la app** con enlaces `tino://nuevo`
  (por ejemplo `tino://nuevo?categoria=Ocio&importe=12.50`), para usarlos
  desde Atajos o con el **Toque posterior** de iOS (dos toques en la parte
  de atrás del iPhone).
- **Aviso al pagar con Apple Pay**: una acción propia de Atajos (*App
  Intent*) que la automatización «Transacción» ejecuta al pagar. TINO manda
  una **notificación local** con el importe y el comercio; al tocarla se
  abre la calculadora rellena y propone la categoría que usaste la última
  vez en ese comercio. Nunca se guarda nada sin confirmarlo.

**Ver y organizar**
- **Periodos**: día, semana, mes, año, todo o un rango a medida, cambiando
  con flechas o deslizando el dedo.
- **Cuentas y transferencias** entre ellas, con saldo por cuenta y filtro
  por cuenta en todas las pantallas.
- **Presupuestos** mensuales por categoría (o varias juntas) y global, con
  avisos al llegar al 80 % y al 100 %.
- **Movimientos recurrentes** (nómina, suscripciones, ahorro…) que se
  apuntan solos el día que toca y se revisan al abrir la app.
- **Estadísticas**: comparación con el periodo anterior, gasto por
  categoría, evolución de los últimos meses, media diaria y proyección a fin
  de mes.
- **Búsqueda**, edición, duplicado y borrado con «Deshacer».
- **Modo oscuro** automático y diseño adaptado desde el iPhone SE hasta los
  Pro Max.

## Stack y decisiones técnicas

| | |
|---|---|
| Lenguaje y framework | Dart y Flutter, solo iOS |
| Base de datos | [drift](https://drift.simonbinder.eu/) (SQLite) |
| Estado | [Riverpod](https://riverpod.dev/) |
| Navegación | [go_router](https://pub.dev/packages/go_router) |
| Gráficos | [fl_chart](https://pub.dev/packages/fl_chart) |
| Nativo | Swift: App Intents y `UserNotifications` |

- **La interfaz se actualiza sola.** Las consultas de drift devuelven
  `Stream`s; Riverpod los expone a las pantallas, así que al guardar un
  gasto se redibuja todo lo que depende de él sin refrescar nada a mano.
- **Dinero sin errores de redondeo.** Los importes se guardan como
  céntimos enteros (`int`), nunca como `double`. La calculadora trabaja con
  **fracciones exactas** (`BigInt`), así que 10 ÷ 3 × 3 da 10 y no 9,99, y
  solo se redondea una vez al final. El formato (`1.234,56 €`) es propio,
  igual en Dart y en Swift.
- **Archivar en vez de borrar.** Las cuentas y categorías con movimientos
  no se borran: se archivan y se ocultan, para que el historial no pierda
  información.
- **Migraciones de la base de datos** versionadas, con un test que parte
  del esquema anterior y comprueba que los datos sobreviven a la migración.
- **Enlaces como funciones puras.** Todo lo que entra por `tino://` pasa
  por una sola función sin efectos secundarios que lo convierte en una ruta
  interna; el router, los Atajos y las notificaciones usan ese mismo camino.
- **Código nativo mínimo y probado.** El App Intent, la notificación y el
  canal con Flutter están en `ios/Runner/AppDelegate.swift`. La lectura del
  importe que manda Atajos («12,50 €», «€12.50», «1,234.56 €»…) se hace sin
  `Double` y tiene sus propios tests **XCTest**.
- **Tests que montan las pantallas** en tres tamaños (iPhone SE, 13 mini y
  17 Pro Max) y fallan si algo se desborda o no se puede tocar.

## Estructura

```
lib/
├── core/            Router, enlaces tino://, tema, utilidades (dinero,
│                    fechas, calculadora con fracciones)
├── data/
│   ├── database/    Tablas de drift, datos iniciales y migraciones
│   ├── models/      Modelos (periodos, estadísticas, repeticiones…)
│   └── repositories/  Única capa que habla con la base de datos
├── providers/       Providers de Riverpod
├── features/        Una carpeta por pantalla: inicio, nuevo_movimiento,
│                    movimientos, estadisticas, presupuestos, recurrentes,
│                    gestion (cuentas y categorías) y avisos (Apple Pay)
└── widgets/         Componentes comunes
ios/Runner/          AppDelegate.swift: App Intent, notificaciones y canal
ios/RunnerTests/     Tests XCTest del código Swift
test/                Tests unitarios y de pantallas
```

El flujo es siempre el mismo: **pantalla → provider → repositorio → drift**.
Las pantallas no conocen SQL; los repositorios no conocen widgets.

## Cómo ejecutarla

Necesitas Flutter 3.47 o posterior y Xcode con un simulador de iOS (la app
funciona desde iOS 15; el aviso de Apple Pay, desde iOS 16).

```sh
flutter pub get
flutter run            # en el simulador o iPhone elegido
```

### Tests

```sh
flutter analyze
flutter test           # 174 tests de Dart (lógica, base de datos y pantallas)
```

Tests de Swift (14 tests XCTest). La primera vez, genera antes la
configuración de Xcode con `flutter build ios --simulator --debug`:

```sh
xcodebuild test -workspace ios/Runner.xcworkspace -scheme Runner \
  -destination 'platform=iOS Simulator,name=<nombre de tu simulador>' \
  -only-testing:RunnerTests
```

## Hoja de ruta

- Widget para la pantalla de inicio del iPhone.
- Bloqueo con Face ID.
- Varias divisas.
- Exportar a CSV y copias de seguridad.
- Icono propio.

---

Desarrollado por Samuel con ayuda de Claude Code (IA) como asistente de programación.

### Summary (English)

TINO is a personal expense tracker for iPhone, built with Flutter and a
small native Swift layer. Expenses are entered by hand in a couple of taps
and everything stays on the device: no accounts, no servers, no bank
connections. Features include a category ring, a built-in calculator,
flexible periods, accounts and transfers, monthly budgets with alerts,
recurring transactions, statistics, `tino://` quick-entry links (Shortcuts
and Back Tap) and an Apple Pay notification via an App Intent. Tech: drift
(SQLite) with reactive streams, Riverpod, go_router, fl_chart, integer-cent
amounts with exact-fraction arithmetic, versioned database migrations,
widget tests on three iPhone sizes and XCTest for the Swift code.

© 2026 Samuel Mouriño. Todos los derechos reservados.
