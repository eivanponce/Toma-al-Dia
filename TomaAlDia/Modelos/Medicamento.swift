import Foundation
import SwiftData

/// Tipo de pauta guardado en SwiftData (campos planos, ver plan.md §5).
enum TipoDePauta: String, Codable, CaseIterable {
    case diaria, cadaHoras, cadaPeriodo, alternancia
}

@Model
final class Medicamento {
    @Attribute(.unique) var id: UUID
    var nombre: String
    var dosis: String?
    var tipoAvisoBruto: String
    var tipoPautaBruto: String
    /// Pauta diaria: minutos desde la medianoche de cada hora.
    var horasDiarias: [Int]
    /// N de "cada N horas" o "cada N días/semanas/meses".
    var intervalo: Int
    var unidadBruta: String
    var referencia: Date?
    var alternancia: Alternancia?
    /// 0 o 1 dentro de su alternancia.
    var ordenEnAlternancia: Int
    var creado: Date

    init(nombre: String, dosis: String?, tipoAviso: TipoAvisoMotor, creado: Date) {
        self.id = UUID()
        self.nombre = nombre
        self.dosis = dosis
        self.tipoAvisoBruto = tipoAviso.rawValue
        self.tipoPautaBruto = TipoDePauta.diaria.rawValue
        self.horasDiarias = []
        self.intervalo = 1
        self.unidadBruta = "dias"
        self.referencia = nil
        self.alternancia = nil
        self.ordenEnAlternancia = 0
        self.creado = creado
    }
}

