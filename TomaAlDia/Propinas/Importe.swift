import Foundation

/// Spec 005: los cuatro importes de apoyo (compras consumibles de Apple).
enum Importe: String, CaseIterable, Sendable {
    case cafe = "com.eivanponce.TomaAlDia.propina.cafe"
    case cafeYCruasan = "com.eivanponce.TomaAlDia.propina.cafeYCruasan"
    case comida = "com.eivanponce.TomaAlDia.propina.comida"
    case granApoyo = "com.eivanponce.TomaAlDia.propina.granApoyo"

    /// De menor a mayor (RF-3).
    static let todos: [Importe] = [.cafe, .cafeYCruasan, .comida, .granApoyo]

    var identificador: String { rawValue }

    /// Precio de referencia en euros (el real lo da Apple para cada tienda).
    var precioDeReferencia: Decimal {
        switch self {
        case .cafe: Decimal(string: "0.99")!
        case .cafeYCruasan: Decimal(string: "2.99")!
        case .comida: Decimal(string: "4.99")!
        case .granApoyo: Decimal(string: "9.99")!
        }
    }

    var emoji: String {
        switch self {
        case .cafe: "☕"
        case .cafeYCruasan: "🥐"
        case .comida: "🍽️"
        case .granApoyo: "🎁"
        }
    }

    /// Nombre en el idioma del iPhone, sin emoji (RNF-6: VoiceOver lo lee limpio).
    var nombre: String {
        switch self {
        case .cafe: String(localized: "propinas.importe.cafe")
        case .cafeYCruasan: String(localized: "propinas.importe.cafeYCruasan")
        case .comida: String(localized: "propinas.importe.comida")
        case .granApoyo: String(localized: "propinas.importe.granApoyo")
        }
    }
}

/// Un importe con el precio que da Apple para la tienda del usuario.
struct OfertaPropina: Identifiable, Equatable, Sendable {
    let importe: Importe
    /// Precio formateado por Apple en la moneda del usuario ("0,99 €", "$0.99").
    let precio: String
    let valor: Decimal
    var id: String { importe.rawValue }
}

enum ResultadoCompra: Sendable, Equatable {
    case completada, cancelada, pendiente, fallo
}

/// Lo que el modelo necesita de la tienda (StoreKit en la app, un doble en los tests).
@MainActor
protocol TiendaDePropinas: AnyObject {
    func cargar(_ importes: [Importe]) async throws -> [OfertaPropina]
    func comprar(_ importe: Importe) async -> ResultadoCompra
    /// Escucha las propinas completadas fuera del flujo de la hoja (aprobadas más tarde o sin terminar)
    /// y llama a `alCompletar` por cada una (RF-7, RF-10).
    func escucharTransacciones(_ alCompletar: @escaping @MainActor () -> Void) -> Task<Void, Never>
}
