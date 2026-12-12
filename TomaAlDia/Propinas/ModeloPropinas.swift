import Foundation
import Observation

/// Spec 005: estado de la hoja de apoyo y "ha invitado".
@MainActor
@Observable
final class ModeloPropinas {
    enum Estado: Equatable {
        case cargando
        case disponibles([OfertaPropina])
        case comprando([OfertaPropina])
        case gracias
        case pendiente
        case fallo([OfertaPropina])
        case noDisponible
    }

    static let claveHaInvitado = "haInvitado"

    private(set) var estado: Estado = .cargando
    /// Se guarda en el iPhone: se mantiene al actualizar y se pierde al reinstalar (RF-2).
    private(set) var haInvitado: Bool

    private let tienda: any TiendaDePropinas
    private let almacen: UserDefaults
    private let limite: Duration
    private var escucha: Task<Void, Never>?

    init(tienda: any TiendaDePropinas, almacen: UserDefaults = .standard, limite: Duration = .seconds(10)) {
        self.tienda = tienda
        self.almacen = almacen
        self.limite = limite
        self.haInvitado = almacen.bool(forKey: Self.claveHaInvitado)
    }

    /// RF-3, RF-3b, RF-8. También sirve para "Reintentar".
    func abrirHoja() async {
        if case .comprando = estado { return }
        estado = .cargando
        let tienda = self.tienda, limite = self.limite
        // Lo primero que llegue: los importes o el límite de tiempo (RF-3b).
        let ofertas: [OfertaPropina]? = await withCheckedContinuation { continuacion in
            let primero = PrimeraRespuesta(continuacion)
            let temporizador = Task { @MainActor in
                try? await Task.sleep(for: limite)
                if !Task.isCancelled { primero.resolver(nil) }
            }
            Task { @MainActor in
                primero.resolver(try? await tienda.cargar(Importe.todos))
                temporizador.cancel() // los importes llegaron antes que el límite
            }
        }
        if let ofertas, !ofertas.isEmpty {
            estado = .disponibles(ofertas.sorted { $0.valor < $1.valor })
        } else {
            estado = .noDisponible
        }
    }

    /// RF-4 a RF-9. Un segundo toque mientras se paga no hace nada.
    func invitar(_ oferta: OfertaPropina) async {
        let ofertas: [OfertaPropina]
        switch estado {
        case .disponibles(let lista), .fallo(let lista): ofertas = lista
        default: return
        }
        estado = .comprando(ofertas)
        switch await tienda.comprar(oferta.importe) {
        case .completada: registrarApoyo()
        case .cancelada: estado = .disponibles(ofertas)
        case .pendiente: estado = .pendiente
        case .fallo: estado = .fallo(ofertas)
        }
    }

    /// RF-7 y RF-10: propinas que se completan fuera de la hoja.
    func empezarAEscuchar() {
        guard escucha == nil else { return }
        escucha = tienda.escucharTransacciones { [weak self] in self?.registrarApoyo() }
    }

    private func registrarApoyo() {
        haInvitado = true
        almacen.set(true, forKey: Self.claveHaInvitado)
        switch estado {
        case .comprando, .pendiente: estado = .gracias
        default: break
        }
    }
}

/// Reanuda la continuación solo con la primera respuesta.
@MainActor
private final class PrimeraRespuesta {
    private var continuacion: CheckedContinuation<[OfertaPropina]?, Never>?

    init(_ continuacion: CheckedContinuation<[OfertaPropina]?, Never>) {
        self.continuacion = continuacion
    }

    func resolver(_ valor: [OfertaPropina]?) {
        continuacion?.resume(returning: valor)
        continuacion = nil
    }
}
