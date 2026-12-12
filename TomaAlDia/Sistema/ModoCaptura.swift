#if DEBUG
import Foundation

/// Spec 006 (RF-9): opciones para generar las capturas de la tienda. Solo en desarrollo.
enum ModoCaptura {
    /// `-capturaTienda`: capturas para la App Store (no se piden permisos, para que ningún diálogo tape la pantalla).
    static var tienda: Bool { ProcessInfo.processInfo.arguments.contains("-capturaTienda") }
    /// `-capturaFormulario`: abre la edición de un medicamento de ejemplo.
    static var formulario: Bool { ProcessInfo.processInfo.arguments.contains("-capturaFormulario") }
    /// `-capturaPropinas`: abre la hoja de apoyo con una tienda de ejemplo.
    static var propinas: Bool { ProcessInfo.processInfo.arguments.contains("-capturaPropinas") }

    /// Idioma de la app (el que eligió iOS según `-AppleLanguages`).
    static var idioma: String { Bundle.main.preferredLocalizations.first ?? "es" }
}

/// Tienda de ejemplo para la captura de propinas: precios parecidos a los de Apple en la moneda de la región.
@MainActor
final class TiendaDeEjemplo: TiendaDePropinas {
    func cargar(_ importes: [Importe]) async throws -> [OfertaPropina] {
        let moneda = Locale.current.currency?.identifier ?? "EUR"
        let precios = Self.precios[moneda] ?? [0.99, 2.99, 4.99, 9.99]
        return zip(importes, precios).map { importe, precio in
            let valor = Decimal(precio)
            return OfertaPropina(importe: importe, precio: valor.formatted(.currency(code: moneda)), valor: valor)
        }
    }

    func comprar(_ importe: Importe) async -> ResultadoCompra { .completada }

    func escucharTransacciones(_ alCompletar: @escaping @MainActor () -> Void) -> Task<Void, Never> { Task {} }

    /// Aproximación a los precios de Apple equivalentes a 0,99 / 2,99 / 4,99 / 9,99 €.
    private static let precios: [String: [Double]] = [
        "JPY": [160, 480, 800, 1600], "KRW": [1400, 4400, 7500, 14000], "CNY": [6, 18, 30, 68],
        "TWD": [30, 90, 150, 300], "HKD": [8, 23, 38, 78], "INR": [99, 249, 449, 899], "RUB": [99, 299, 499, 999],
        "UAH": [49, 129, 219, 449], "PLN": [4.99, 12.99, 22.99, 44.99], "CZK": [25, 75, 129, 259],
        "HUF": [349, 1090, 1790, 3590], "TRY": [39.99, 119.99, 199.99, 399.99], "THB": [35, 99, 179, 349],
        "VND": [25000, 75000, 129000, 249000], "IDR": [15000, 45000, 79000, 149000], "MYR": [4.9, 13.9, 22.9, 44.9],
        "SEK": [12, 35, 59, 119], "NOK": [12, 35, 59, 119], "DKK": [9, 25, 39, 79], "RON": [4.99, 14.99, 24.99, 49.99],
        "BRL": [5.9, 17.9, 29.9, 59.9],
    ]
}
#endif
