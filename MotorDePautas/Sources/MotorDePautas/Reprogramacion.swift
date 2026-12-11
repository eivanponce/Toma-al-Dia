import Foundation

public enum Reprogramacion {
    /// RF-7: la referencia que se propone al editar es la próxima toma (las diarias no tienen).
    public static func referenciaPropuesta(de pauta: Pauta, ahora: Date, calendario: Calendar) -> Date? {
        guard pauta.admiteReprogramar else { return nil }
        return CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: ahora, calendario: calendario)
    }

    public static func referenciaPropuesta(de alternancia: PautaAlternancia, ahora: Date) -> TomaDeAlternancia {
        CalculadoraDeTomas.siguienteToma(de: alternancia, despuesDe: ahora)
    }

    /// RF-32: la hora elegida (sin segundos) pasa a ser la nueva referencia.
    public static func reprogramar(_ pauta: Pauta, nuevaReferencia: Date, calendario: Calendar) -> Pauta {
        let referencia = truncarAlMinuto(nuevaReferencia, calendario: calendario)
        switch pauta {
        case .diaria: return pauta
        case .cadaHoras(let n, _): return .cadaHoras(n: n, referencia: referencia)
        case .cadaPeriodo(let n, let unidad, _): return .cadaPeriodo(n: n, unidad: unidad, referencia: referencia)
        }
    }

    public static func reprogramar(_ alternancia: PautaAlternancia, nuevaReferencia: Date, ordenQueToma: Int, calendario: Calendar) -> PautaAlternancia {
        PautaAlternancia(intervaloHoras: alternancia.intervaloHoras,
                         referencia: truncarAlMinuto(nuevaReferencia, calendario: calendario),
                         ordenQueEmpieza: ordenQueToma == 1 ? 1 : 0)
    }
}
