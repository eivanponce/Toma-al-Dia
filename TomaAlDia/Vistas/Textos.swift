import Foundation
import MotorDePautas

/// Textos que se construyen en código. Todos salen de Localizable.xcstrings (principio 6).
enum Textos {
    static let localeEspanol = Locale(identifier: "es_ES")

    static var tituloAviso: String { String(localized: "aviso.titulo") }
    static var tituloRecordatorio: String { String(localized: "recordatorio.titulo") }
    static var cuerpoRecordatorio: String { String(localized: "recordatorio.cuerpo") }

    static func cuerpoAviso(_ medicamentos: [DatosMedicamento]) -> String {
        String(localized: "aviso.cuerpo \(lista(medicamentos))")
    }

    static func tituloAlarma(_ medicamentos: [DatosMedicamento]) -> LocalizedStringResource {
        LocalizedStringResource("alarma.titulo \(lista(medicamentos))")
    }

    /// "Ibuprofeno (600 mg) y Antibiótico".
    static func lista(_ medicamentos: [DatosMedicamento]) -> String {
        let nombres = medicamentos.map { conDosis(nombre: $0.nombre, dosis: $0.dosis) }
        let formato = ListFormatter()
        formato.locale = localeEspanol
        return formato.string(from: nombres) ?? nombres.joined(separator: ", ")
    }

    static func conDosis(nombre: String, dosis: String?) -> String {
        guard let dosis, !dosis.isEmpty else { return nombre }
        return String(localized: "medicamento.conDosis \(nombre) \(dosis)")
    }

    static func descripcion(_ pauta: Pauta, calendario: Calendar) -> String {
        switch pauta {
        case .diaria(let horas):
            let textos = horas.sorted().map { hora(minutos: $0.minutosDesdeMedianoche, calendario: calendario) }
            let formato = ListFormatter()
            formato.locale = localeEspanol
            let lista = formato.string(from: textos) ?? textos.joined(separator: ", ")
            return String(localized: "pauta.diaria \(lista)")
        case .cadaHoras(let n, _):
            return n == 1 ? String(localized: "pauta.cadaHora") : String(localized: "pauta.cadaHoras \(n)")
        case .cadaPeriodo(let n, let unidad, _):
            switch unidad {
            case .dias: return n == 1 ? String(localized: "pauta.cadaDia") : String(localized: "pauta.cadaDias \(n)")
            case .semanas: return n == 1 ? String(localized: "pauta.cadaSemana") : String(localized: "pauta.cadaSemanas \(n)")
            case .meses: return n == 1 ? String(localized: "pauta.cadaMes") : String(localized: "pauta.cadaMeses \(n)")
            }
        }
    }

    static func descripcionAlternancia(intervaloHoras: Int) -> String {
        String(localized: "alternancia.descripcion \(intervaloHoras)")
    }

    static func hora(minutos: Int, calendario: Calendar) -> String {
        var componentes = DateComponents()
        componentes.hour = minutos / 60
        componentes.minute = minutos % 60
        let fecha = calendario.date(from: componentes) ?? .now
        return soloHora(fecha, calendario: calendario)
    }

    static func soloHora(_ fecha: Date, calendario: Calendar) -> String {
        var estilo = Date.FormatStyle(date: .omitted, time: .shortened, locale: localeEspanol, calendar: calendario)
        estilo.timeZone = calendario.timeZone
        return fecha.formatted(estilo)
    }

    /// "21:00" si es hoy; "mar, 12 dic, 9:00" si es otro día.
    static func momento(_ fecha: Date, ahora: Date, calendario: Calendar) -> String {
        if calendario.isDate(fecha, inSameDayAs: ahora) { return soloHora(fecha, calendario: calendario) }
        var estilo = Date.FormatStyle(locale: localeEspanol, calendar: calendario)
            .weekday(.abbreviated).day().month(.abbreviated).hour().minute()
        estilo.timeZone = calendario.timeZone
        return fecha.formatted(estilo)
    }

    static func error(_ error: ErrorDeValidacion, calendario: Calendar) -> String {
        switch error {
        case .nombreVacio: String(localized: "error.nombreVacio")
        case .nombreDemasiadoLargo: String(localized: "error.nombreDemasiadoLargo")
        case .nombreRepetido: String(localized: "error.nombreRepetido")
        case .dosisDemasiadoLarga: String(localized: "error.dosisDemasiadoLarga")
        case .sinHoras: String(localized: "error.sinHoras")
        case .demasiadasHoras: String(localized: "error.demasiadasHoras")
        case .horasRepetidas: String(localized: "error.horasRepetidas")
        case .intervaloFueraDeRango: String(localized: "error.intervaloFueraDeRango")
        case .nombresIgualesEnAlternancia: String(localized: "error.nombresIgualesEnAlternancia")
        case .referenciaFueraDeRango(let desde, let hasta):
            String(localized: "error.referenciaFueraDeRango \(momento(desde, ahora: .distantPast, calendario: calendario)) \(momento(hasta, ahora: .distantPast, calendario: calendario))")
        }
    }
}
