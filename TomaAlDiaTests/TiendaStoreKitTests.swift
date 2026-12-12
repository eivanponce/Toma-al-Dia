import StoreKit
import StoreKitTest
import Testing
@testable import TomaAlDia

/// Espera hasta que se cumpla una condición (máximo `segundos`).
@MainActor
func esperar(_ segundos: Double = 5, hasta condicion: () -> Bool) async {
    let fin = Date.now.addingTimeInterval(segundos)
    while !condicion() && Date.now < fin { try? await Task.sleep(for: .milliseconds(50)) }
}

@MainActor
/// Desactivados: al ejecutar con xcodebuild, SKTestSession no puede guardar su configuración en el simulador
/// ("Error saving configuration file: SKInternalErrorDomain Code=3") y StoreKit devuelve 0 productos. No es el formato
/// del .storekit (con la versión 5, la app sí carga los productos desde Xcode). La lógica está cubierta por
/// ModeloPropinasTests; la tienda real se prueba a mano (Xcode con Propinas.storekit y TestFlight).
@Suite("Tienda de propinas con StoreKit (spec 005)", .serialized,
       .disabled("SKTestSession falla con xcodebuild en este entorno (SKInternalErrorDomain 3)"))
struct TiendaStoreKitTests {
    let sesion: SKTestSession

    init() throws {
        sesion = try SKTestSession(configurationFileNamed: "Propinas")
        sesion.resetToDefaultState()
        sesion.disableDialogs = true
        sesion.clearTransactions()
    }

    @Test("Carga los cuatro importes ordenados con su precio (RF-3)")
    func cargar() async throws {
        let ofertas = try await TiendaStoreKit().cargar(Importe.todos)
        #expect(ofertas.map(\.importe) == [.cafe, .cafeYCruasan, .comida, .granApoyo])
        #expect(ofertas.allSatisfy { !$0.precio.isEmpty })
    }

    @Test("Compra completada y terminada ante Apple (RF-5)")
    func completada() async throws {
        let tienda = TiendaStoreKit()
        _ = try await tienda.cargar(Importe.todos)
        #expect(await tienda.comprar(.cafe) == .completada)
        var sinTerminar = 0
        for await _ in Transaction.unfinished { sinTerminar += 1 }
        #expect(sinTerminar == 0)
    }

    @Test("«Pedir la compra»: pendiente y, al aprobarse, gracias (RF-7)")
    func pendienteYAprobada() async throws {
        sesion.askToBuyEnabled = true
        let tienda = TiendaStoreKit()
        let modelo = ModeloPropinas(tienda: tienda, almacen: UserDefaults(suiteName: UUID().uuidString)!)
        modelo.empezarAEscuchar()
        await modelo.abrirHoja()
        guard case .disponibles(let ofertas) = modelo.estado else { Issue.record("sin ofertas: \(modelo.estado)"); return }
        await modelo.invitar(ofertas[0])
        #expect(modelo.estado == .pendiente)
        let pendiente = try #require(sesion.allTransactions().first { $0.pendingAskToBuyConfirmation })
        try sesion.approveAskToBuyTransaction(identifier: pendiente.identifier)
        await esperar { modelo.haInvitado }
        #expect(modelo.estado == .gracias)
        #expect(modelo.haInvitado)
    }

    @Test("Error de Apple al cargar: no disponible (RF-8)")
    func errorAlCargar() async throws {
        try await sesion.setSimulatedError(.generic(.networkError(URLError(.notConnectedToInternet))), forAPI: .loadProducts)
        let modelo = ModeloPropinas(tienda: TiendaStoreKit(), almacen: UserDefaults(suiteName: UUID().uuidString)!)
        await modelo.abrirHoja()
        #expect(modelo.estado == .noDisponible)
        try await sesion.setSimulatedError(nil, forAPI: .loadProducts)
    }

    @Test("Transacción sin terminar al arrancar: se termina y cuenta como apoyo (RF-10)")
    func sinTerminar() async throws {
        _ = try await sesion.buyProduct(identifier: Importe.comida.identificador)
        let modelo = ModeloPropinas(tienda: TiendaStoreKit(), almacen: UserDefaults(suiteName: UUID().uuidString)!)
        modelo.empezarAEscuchar()
        await esperar { modelo.haInvitado }
        #expect(modelo.haInvitado)
    }
}
