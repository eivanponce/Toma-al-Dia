import Foundation

/// Spec 004 (RF-4b): las tomas se calculan siempre con el calendario gregoriano, en la zona horaria del
/// iPhone, aunque el usuario use otro calendario (budista, japonés, islámico…). Para mostrar fechas se usa
/// el calendario del usuario (`Calendar.autoupdatingCurrent`).
enum Calendario {
    static func deAvisos(zona: TimeZone = .autoupdatingCurrent, locale: Locale = .autoupdatingCurrent) -> Calendar {
        var calendario = Calendar(identifier: .gregorian)
        calendario.timeZone = zona
        calendario.locale = locale
        return calendario
    }
}
