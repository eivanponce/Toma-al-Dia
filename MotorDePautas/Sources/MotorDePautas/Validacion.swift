import Foundation

/// Motivos por los que no se puede guardar un medicamento, una pauta o una alternancia.
public enum ErrorDeValidacion: Equatable, Sendable, Hashable {
    case nombreVacio
    case nombreDemasiadoLargo
    case nombreRepetido
    case dosisDemasiadoLarga
    case sinHoras
    case demasiadasHoras
    case horasRepetidas
    case intervaloFueraDeRango
    case referenciaFueraDeRango(desde: Date, hasta: Date)
    case nombresIgualesEnAlternancia
}

public enum Validacion {
    public static let longitudMaximaNombre = 40
    public static let longitudMaximaDosis = 30
    public static let maximoHorasDiarias = 12
    public static let rangoCadaHoras = 1...24
    public static let rangoPeriodo = 1...30
    public static let rangoAlternancia = 1...12

    /// Nombre sin espacios al principio ni al final.
    public static func normalizarNombre(_ nombre: String) -> String {
        nombre.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Idioma por defecto de las comparaciones (el idioma base de la app).
    public static let localePorDefecto = Locale(identifier: "es_ES")

    /// Clave para comparar nombres sin distinguir mayúsculas ni tildes, con las reglas del idioma
    /// recibido (spec 004, RF-6c: en turco, «I» y «ı» son la misma letra).
    public static func claveDeComparacion(_ nombre: String, locale: Locale = localePorDefecto) -> String {
        normalizarNombre(nombre).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: locale)
    }

    public static func validarDatos(nombre: String, dosis: String?, otrosNombres: [String],
                                    locale: Locale = localePorDefecto) -> [ErrorDeValidacion] {
        var errores: [ErrorDeValidacion] = []
        let limpio = normalizarNombre(nombre)
        if limpio.isEmpty {
            errores.append(.nombreVacio)
        } else if limpio.count > longitudMaximaNombre {
            errores.append(.nombreDemasiadoLargo)
        } else if otrosNombres.map({ claveDeComparacion($0, locale: locale) }).contains(claveDeComparacion(limpio, locale: locale)) {
            errores.append(.nombreRepetido)
        }
        if let dosis, normalizarNombre(dosis).count > longitudMaximaDosis {
            errores.append(.dosisDemasiadoLarga)
        }
        return errores
    }

    public static func validarPauta(_ pauta: Pauta, ahora: Date, calendario: Calendar) -> [ErrorDeValidacion] {
        switch pauta {
        case .diaria(let horas):
            if horas.isEmpty { return [.sinHoras] }
            if horas.count > maximoHorasDiarias { return [.demasiadasHoras] }
            if Set(horas).count != horas.count { return [.horasRepetidas] }
            return []
        case .cadaHoras(let n, let referencia):
            guard rangoCadaHoras.contains(n) else { return [.intervaloFueraDeRango] }
            return validarReferencia(referencia, rango: rangoDeReferencia(de: pauta, ahora: ahora, calendario: calendario))
        case .cadaPeriodo(let n, _, let referencia):
            guard rangoPeriodo.contains(n) else { return [.intervaloFueraDeRango] }
            return validarReferencia(referencia, rango: rangoDeReferencia(de: pauta, ahora: ahora, calendario: calendario))
        }
    }

    public static func validarAlternancia(_ alternancia: PautaAlternancia, nombres: [String], ahora: Date,
                                          locale: Locale = localePorDefecto) -> [ErrorDeValidacion] {
        var errores: [ErrorDeValidacion] = []
        if nombres.count == 2, !normalizarNombre(nombres[0]).isEmpty,
           claveDeComparacion(nombres[0], locale: locale) == claveDeComparacion(nombres[1], locale: locale) {
            errores.append(.nombresIgualesEnAlternancia)
        }
        guard rangoAlternancia.contains(alternancia.intervaloHoras) else { return errores + [.intervaloFueraDeRango] }
        return errores + validarReferencia(alternancia.referencia, rango: rangoDeReferencia(deAlternancia: alternancia.intervaloHoras, ahora: ahora))
    }

    /// Rango permitido para la hora de referencia: un intervalo antes y después de `ahora`.
    public static func rangoDeReferencia(de pauta: Pauta, ahora: Date, calendario: Calendar) -> ClosedRange<Date>? {
        switch pauta {
        case .diaria:
            return nil
        case .cadaHoras(let n, _):
            let margen = TimeInterval(max(n, 1)) * 3600
            return ahora.addingTimeInterval(-margen)...ahora.addingTimeInterval(margen)
        case .cadaPeriodo(let n, let unidad, _):
            let valor = max(n, 1)
            guard let desde = calendario.date(byAdding: unidad.componente, value: -valor, to: ahora),
                  let hasta = calendario.date(byAdding: unidad.componente, value: valor, to: ahora) else { return nil }
            return desde...hasta
        }
    }

    /// En la alternancia, el intervalo es el ciclo completo: 2·H horas.
    public static func rangoDeReferencia(deAlternancia intervaloHoras: Int, ahora: Date) -> ClosedRange<Date> {
        let margen = TimeInterval(2 * max(intervaloHoras, 1)) * 3600
        return ahora.addingTimeInterval(-margen)...ahora.addingTimeInterval(margen)
    }

    private static func validarReferencia(_ referencia: Date, rango: ClosedRange<Date>?) -> [ErrorDeValidacion] {
        guard let rango, !rango.contains(referencia) else { return [] }
        return [.referenciaFueraDeRango(desde: rango.lowerBound, hasta: rango.upperBound)]
    }
}
