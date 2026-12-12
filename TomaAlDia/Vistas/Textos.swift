import Foundation
import MotorDePautas

/// Textos que se construyen en código. Todos salen de Localizable.xcstrings (principio 6).
/// Spec 004: fechas, horas y listas con el idioma, la región y el calendario del iPhone (RF-4, RF-5).
enum Textos {
    /// Calendario para **mostrar** fechas: el del usuario, con la zona horaria del calendario de cálculo.
    static func calendarioParaMostrar(_ calendario: Calendar) -> Calendar {
        var delUsuario = Calendar.autoupdatingCurrent
        delUsuario.timeZone = calendario.timeZone
        return delUsuario
    }

    static var tituloAviso: String { String(localized: "aviso.titulo") }
    static var tituloRecordatorio: String { String(localized: "recordatorio.titulo") }
    static var cuerpoRecordatorio: String { String(localized: "recordatorio.cuerpo") }

    static func cuerpoAviso(_ medicamentos: [DatosMedicamento]) -> String {
        String(localized: "aviso.cuerpo \(lista(medicamentos))")
    }

    static func tituloAlarma(_ medicamentos: [DatosMedicamento]) -> LocalizedStringResource {
        LocalizedStringResource("alarma.titulo \(lista(medicamentos))")
    }

    /// "Ibuprofeno (600 mg) y Antibiótico" / "Ibuprofen (600 mg) and Antibiotic".
    static func lista(_ medicamentos: [DatosMedicamento], locale: Locale = .autoupdatingCurrent) -> String {
        unir(medicamentos.map { conDosis(nombre: $0.nombre, dosis: $0.dosis) }, locale: locale)
    }

    static func unir(_ textos: [String], locale: Locale = .autoupdatingCurrent) -> String {
        let formato = ListFormatter()
        formato.locale = locale
        return formato.string(from: textos) ?? textos.joined(separator: ", ")
    }

    static func conDosis(nombre: String, dosis: String?) -> String {
        guard let dosis, !dosis.isEmpty else { return nombre }
        return String(localized: "medicamento.conDosis \(nombre) \(dosis)")
    }

    static func descripcion(_ pauta: Pauta, calendario: Calendar) -> String {
        switch pauta {
        case .diaria(let horas):
            let textos = horas.sorted().map { hora(minutos: $0.minutosDesdeMedianoche, calendario: calendario) }
            return String(localized: "pauta.diaria \(unir(textos))")
        case .cadaHoras(let n, _):
            return String(localized: "pauta.cadaHoras \(n)")
        case .cadaPeriodo(let n, let unidad, _):
            return cadaPeriodo(n, unidad)
        }
    }

    /// Frase completa con su unidad y su plural (spec 004, RF-6 y RF-6b): "Cada 2 semanas".
    static func cadaPeriodo(_ n: Int, _ unidad: UnidadPeriodo) -> String {
        switch unidad {
        case .dias: String(localized: "pauta.cadaDias \(n)")
        case .semanas: String(localized: "pauta.cadaSemanas \(n)")
        case .meses: String(localized: "pauta.cadaMeses \(n)")
        }
    }

    static func descripcionAlternancia(intervaloHoras: Int) -> String {
        String(localized: "alternancia.descripcion \(intervaloHoras)")
    }

    static func hora(minutos: Int, calendario: Calendar, locale: Locale = .autoupdatingCurrent) -> String {
        var componentes = DateComponents()
        componentes.hour = minutos / 60
        componentes.minute = minutos % 60
        let fecha = calendario.date(from: componentes) ?? .now
        return soloHora(fecha, calendario: calendario, locale: locale)
    }

    static func soloHora(_ fecha: Date, calendario: Calendar, locale: Locale = .autoupdatingCurrent) -> String {
        var estilo = Date.FormatStyle(date: .omitted, time: .shortened, locale: locale, calendar: calendarioParaMostrar(calendario))
        estilo.timeZone = calendario.timeZone
        return fecha.formatted(estilo)
    }

    /// "21:00" si es hoy; "mar, 12 dic, 9:00" si es otro día (en el formato del iPhone).
    static func momento(_ fecha: Date, ahora: Date, calendario: Calendar, locale: Locale = .autoupdatingCurrent) -> String {
        if calendario.isDate(fecha, inSameDayAs: ahora) { return soloHora(fecha, calendario: calendario, locale: locale) }
        var estilo = Date.FormatStyle(locale: locale, calendar: calendarioParaMostrar(calendario))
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
