import Foundation
import SwiftData

@Model
final class Alternancia {
    @Attribute(.unique) var id: UUID
    var intervaloHoras: Int
    var referencia: Date
    /// Medicamento (0 o 1) que toma en la hora de referencia.
    var ordenQueEmpieza: Int
    /// Al borrar la alternancia se borran sus dos medicamentos (RF-13).
    @Relationship(deleteRule: .cascade, inverse: \Medicamento.alternancia)
    var medicamentos: [Medicamento]
    var creado: Date

    init(intervaloHoras: Int, referencia: Date, ordenQueEmpieza: Int, creado: Date) {
        self.id = UUID()
        self.intervaloHoras = intervaloHoras
        self.referencia = referencia
        self.ordenQueEmpieza = ordenQueEmpieza
        self.medicamentos = []
        self.creado = creado
    }
}
