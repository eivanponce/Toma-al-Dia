import Foundation
import Testing
@testable import TomaAlDia

/// Tienda de propinas falsa: devuelve lo que se le diga, con un retardo opcional.
@MainActor
final class TiendaFalsa: TiendaDePropinas {
    var ofertas: [OfertaPropina] = Importe.todos.reversed().map {
        OfertaPropina(importe: $0, precio: "\($0.precioDeReferencia) €", valor: $0.precioDeReferencia)
    }
    var errorAlCargar = false
    var retardoAlCargar: Duration = .zero
    var resultado: ResultadoCompra = .completada
    var retardoAlComprar: Duration = .zero
    private(set) var compras = 0
    var alCompletarFuera: (@MainActor () -> Void)?

    func cargar(_ importes: [Importe]) async throws -> [OfertaPropina] {
        try await Task.sleep(for: retardoAlCargar)
        if errorAlCargar { throw URLError(.notConnectedToInternet) }
        return ofertas
    }

    func comprar(_ importe: Importe) async -> ResultadoCompra {
        compras += 1
        try? await Task.sleep(for: retardoAlComprar)
        return resultado
    }

    func escucharTransacciones(_ alCompletar: @escaping @MainActor () -> Void) -> Task<Void, Never> {
        alCompletarFuera = alCompletar
        return Task {}
    }
}

@MainActor
@Suite("Modelo de propinas (spec 005)")
struct ModeloPropinasTests {
    let almacen = UserDefaults(suiteName: "ModeloPropinasTests-\(UUID().uuidString)")!

    func modelo(_ tienda: TiendaFalsa, limite: Duration = .seconds(10)) -> ModeloPropinas {
        ModeloPropinas(tienda: tienda, almacen: almacen, limite: limite)
    }

    @Test("Carga los importes ordenados de menor a mayor (RF-3)")
    func ordenados() async {
        let m = modelo(TiendaFalsa())
        await m.abrirHoja()
        guard case .disponibles(let ofertas) = m.estado else { Issue.record("estado \(m.estado)"); return }
        #expect(ofertas.map(\.importe) == [.cafe, .cafeYCruasan, .comida, .granApoyo])
    }

    @Test("Pago completado: gracias y «ha invitado», que se recuerda (RF-2, RF-5)")
    func completada() async throws {
        let m = modelo(TiendaFalsa())
        #expect(!m.haInvitado)
        await m.abrirHoja()
        guard case .disponibles(let ofertas) = m.estado else { Issue.record("sin ofertas"); return }
        await m.invitar(try #require(ofertas.first))
        #expect(m.estado == .gracias)
        #expect(m.haInvitado)
        #expect(modelo(TiendaFalsa()).haInvitado) // se recuerda (se mantiene al actualizar)
    }

    @Test("Pago cancelado: vuelve a los importes sin error (RF-6)")
    func cancelada() async throws {
        let tienda = TiendaFalsa(); tienda.resultado = .cancelada
        let m = modelo(tienda)
        await m.abrirHoja()
        guard case .disponibles(let ofertas) = m.estado else { return }
        await m.invitar(ofertas[0])
        #expect(m.estado == .disponibles(ofertas))
        #expect(!m.haInvitado)
    }

    @Test("Pago pendiente y aprobado después (RF-7)")
    func pendiente() async throws {
        let tienda = TiendaFalsa(); tienda.resultado = .pendiente
        let m = modelo(tienda)
        m.empezarAEscuchar()
        await m.abrirHoja()
        guard case .disponibles(let ofertas) = m.estado else { return }
        await m.invitar(ofertas[0])
        #expect(m.estado == .pendiente)
        tienda.alCompletarFuera?() // Apple aprueba la compra con la app abierta
        #expect(m.estado == .gracias)
        #expect(m.haInvitado)
    }

    @Test("Pago fallido: mensaje y se puede reintentar (RF-9)")
    func fallo() async throws {
        let tienda = TiendaFalsa(); tienda.resultado = .fallo
        let m = modelo(tienda)
        await m.abrirHoja()
        guard case .disponibles(let ofertas) = m.estado else { return }
        await m.invitar(ofertas[0])
        #expect(m.estado == .fallo(ofertas))
    }

    @Test("Sin compras disponibles: mensaje y reintentar (RF-8)")
    func sinCompras() async {
        let tienda = TiendaFalsa(); tienda.errorAlCargar = true
        let m = modelo(tienda)
        await m.abrirHoja()
        #expect(m.estado == .noDisponible)
        tienda.errorAlCargar = false
        await m.abrirHoja() // Reintentar
        if case .disponibles = m.estado {} else { Issue.record("no se recuperó: \(m.estado)") }
    }

    @Test("Si Apple no responde a tiempo, no disponible (RF-3b)")
    func tiempoAgotado() async {
        let tienda = TiendaFalsa(); tienda.retardoAlCargar = .seconds(5)
        let m = modelo(tienda, limite: .milliseconds(100))
        await m.abrirHoja()
        #expect(m.estado == .noDisponible)
    }

    @Test("Dos toques seguidos: un solo pago")
    func dobleToque() async throws {
        let tienda = TiendaFalsa(); tienda.retardoAlComprar = .milliseconds(200)
        let m = modelo(tienda)
        await m.abrirHoja()
        guard case .disponibles(let ofertas) = m.estado else { return }
        async let primero: Void = m.invitar(ofertas[0])
        async let segundo: Void = m.invitar(ofertas[1])
        _ = await (primero, segundo)
        #expect(tienda.compras == 1)
    }

    @Test("Transacción terminada fuera del flujo: «ha invitado» (RF-10)")
    func fueraDelFlujo() {
        let tienda = TiendaFalsa()
        let m = modelo(tienda)
        m.empezarAEscuchar()
        tienda.alCompletarFuera?()
        #expect(m.haInvitado)
    }
}
