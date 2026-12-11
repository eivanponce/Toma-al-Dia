import Foundation
@testable import MotorDePautas

/// Calendario gregoriano fijo en Europe/Madrid: los tests nunca dependen del día de hoy.
func calendarioMadrid() -> Calendar {
    var calendario = Calendar(identifier: .gregorian)
    calendario.timeZone = TimeZone(identifier: "Europe/Madrid")!
    calendario.locale = Locale(identifier: "es_ES")
    return calendario
}

/// Fecha en hora local de Madrid con el formato "aaaa-MM-dd HH:mm".
func fecha(_ texto: String) -> Date {
    let formato = DateFormatter()
    formato.calendar = calendarioMadrid()
    formato.timeZone = calendarioMadrid().timeZone
    formato.locale = Locale(identifier: "en_US_POSIX")
    formato.dateFormat = "yyyy-MM-dd HH:mm"
    guard let resultado = formato.date(from: texto) else { fatalError("Fecha no válida: \(texto)") }
    return resultado
}

/// Fecha UTC con el formato ISO 8601 ("2026-10-25T00:30:00Z").
func fechaUTC(_ texto: String) -> Date {
    ISO8601DateFormatter().date(from: texto)!
}

func medicamento(_ nombre: String, _ tipo: TipoAviso = .notificacion, dosis: String? = nil) -> DatosMedicamento {
    DatosMedicamento(id: UUID(), nombre: nombre, dosis: dosis, tipo: tipo)
}
