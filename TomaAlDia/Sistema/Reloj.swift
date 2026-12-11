import Foundation

/// Único punto de la app que lee la fecha actual (AGENTS.md, reglas de fechas).
protocol Reloj: Sendable {
    func ahora() -> Date
}

struct RelojDelSistema: Reloj {
    func ahora() -> Date { Date.now }
}
