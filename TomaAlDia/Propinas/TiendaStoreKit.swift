import Foundation
import StoreKit

/// Spec 005: tienda de propinas con StoreKit 2. Apple gestiona el pago; la app no se conecta por su cuenta.
@MainActor
final class TiendaStoreKit: TiendaDePropinas {
    private var productos: [String: Product] = [:]
    private let identificadores = Set(Importe.todos.map(\.identificador))

    func cargar(_ importes: [Importe]) async throws -> [OfertaPropina] {
        let encontrados = try await Product.products(for: importes.map(\.identificador))
        for producto in encontrados { productos[producto.id] = producto }
        return encontrados.compactMap { producto in
            Importe(rawValue: producto.id).map {
                OfertaPropina(importe: $0, precio: producto.displayPrice, valor: producto.price)
            }
        }
        .sorted { $0.valor < $1.valor }
    }

    func comprar(_ importe: Importe) async -> ResultadoCompra {
        guard let producto = try? await producto(de: importe) else { return .fallo }
        do {
            switch try await producto.purchase() {
            case .success(.verified(let transaccion)):
                await transaccion.finish()
                return .completada
            case .success(.unverified):
                return .fallo
            case .pending:
                return .pendiente
            case .userCancelled:
                return .cancelada
            @unknown default:
                return .fallo
            }
        } catch {
            return .fallo
        }
    }

    /// RF-7 y RF-10: primero las propinas sin terminar y después las que lleguen mientras la app está abierta.
    func escucharTransacciones(_ alCompletar: @escaping @MainActor () -> Void) -> Task<Void, Never> {
        let identificadores = self.identificadores
        return Task { @MainActor in
            for await resultado in Transaction.unfinished {
                await Self.atender(resultado, identificadores, alCompletar)
            }
            for await resultado in Transaction.updates {
                await Self.atender(resultado, identificadores, alCompletar)
            }
        }
    }

    private static func atender(_ resultado: VerificationResult<Transaction>, _ identificadores: Set<String>,
                                _ alCompletar: @MainActor () -> Void) async {
        guard case .verified(let transaccion) = resultado, identificadores.contains(transaccion.productID) else { return }
        await transaccion.finish()
        if transaccion.revocationDate == nil { alCompletar() }
    }

    private func producto(de importe: Importe) async throws -> Product? {
        if let producto = productos[importe.identificador] { return producto }
        let encontrados = try await Product.products(for: [importe.identificador])
        for producto in encontrados { productos[producto.id] = producto }
        return productos[importe.identificador]
    }
}
