import Foundation

/// Calcula las tomas de una pauta. Nunca lee el reloj: "después de" llega como parámetro.
public enum CalculadoraDeTomas {

    /// Primera toma estrictamente posterior a `instante`.
    public static func siguienteToma(de pauta: Pauta, despuesDe instante: Date, calendario: Calendar) -> Date {
        switch pauta {
        case .diaria(let horas):
            return siguienteDiaria(horas: horas, despuesDe: instante, calendario: calendario)
        case .cadaHoras(let n, let referencia):
            return siguienteFija(paso: TimeInterval(n) * 3600, referencia: referencia, despuesDe: instante).instante
        case .cadaPeriodo(let n, let unidad, let referencia):
            return siguientePeriodo(n: n, unidad: unidad, referencia: referencia, despuesDe: instante, calendario: calendario)
        }
    }

    /// Tomas en el intervalo (`despuesDe`, `hasta`].
    public static func tomas(de pauta: Pauta, despuesDe inicio: Date, hasta fin: Date, calendario: Calendar) -> [Date] {
        var resultado: [Date] = []
        var actual = inicio
        while true {
            let siguiente = siguienteToma(de: pauta, despuesDe: actual, calendario: calendario)
            guard siguiente <= fin, siguiente > actual else { break }
            resultado.append(siguiente)
            actual = siguiente
        }
        return resultado
    }

    /// Primera toma de la alternancia estrictamente posterior a `instante`.
    public static func siguienteToma(de alternancia: PautaAlternancia, despuesDe instante: Date) -> TomaDeAlternancia {
        let (fecha, k) = siguienteFija(paso: TimeInterval(alternancia.intervaloHoras) * 3600,
                                       referencia: alternancia.referencia, despuesDe: instante)
        return TomaDeAlternancia(instante: fecha, orden: (alternancia.ordenQueEmpieza + k) % 2)
    }

    /// Tomas de la alternancia en el intervalo (`despuesDe`, `hasta`].
    public static func tomas(de alternancia: PautaAlternancia, despuesDe inicio: Date, hasta fin: Date) -> [TomaDeAlternancia] {
        var resultado: [TomaDeAlternancia] = []
        var actual = inicio
        while true {
            let siguiente = siguienteToma(de: alternancia, despuesDe: actual)
            guard siguiente.instante <= fin else { break }
            resultado.append(siguiente)
            actual = siguiente.instante
        }
        return resultado
    }

    // MARK: - Privado

    /// Secuencia de paso fijo en horas reales: ref + k·paso, con k ≥ 0.
    private static func siguienteFija(paso: TimeInterval, referencia: Date, despuesDe instante: Date) -> (instante: Date, k: Int) {
        guard paso > 0 else { return (referencia, 0) }
        if referencia > instante { return (referencia, 0) }
        var k = Int((instante.timeIntervalSince(referencia) / paso).rounded(.down)) + 1
        // Corrige posibles errores de redondeo.
        while referencia.addingTimeInterval(Double(k - 1) * paso) > instante { k -= 1 }
        while referencia.addingTimeInterval(Double(k) * paso) <= instante { k += 1 }
        return (referencia.addingTimeInterval(Double(k) * paso), k)
    }

    private static func siguienteDiaria(horas: [HoraDelDia], despuesDe instante: Date, calendario: Calendar) -> Date {
        let ordenadas = Array(Set(horas)).sorted()
        guard !ordenadas.isEmpty else { return .distantFuture }
        var dia = calendario.startOfDay(for: instante)
        for _ in 0..<3 {
            for hora in ordenadas {
                if let fecha = calendario.date(bySettingHour: hora.hora, minute: hora.minuto, second: 0, of: dia,
                                               matchingPolicy: .nextTime, repeatedTimePolicy: .first, direction: .forward),
                   fecha > instante,
                   calendario.isDate(fecha, inSameDayAs: dia) {
                    return fecha
                }
            }
            dia = calendario.date(byAdding: .day, value: 1, to: dia) ?? dia.addingTimeInterval(86400)
        }
        return .distantFuture
    }

    private static func siguientePeriodo(n: Int, unidad: UnidadPeriodo, referencia: Date, despuesDe instante: Date, calendario: Calendar) -> Date {
        guard n > 0 else { return .distantFuture }
        if referencia > instante { return referencia }
        // Estimación por debajo y avance: siempre se suma desde la referencia (el día 31 no se arrastra).
        var k = max(0, Int((instante.timeIntervalSince(referencia) / (unidad.segundosMaximos * Double(n))).rounded(.down)) - 1)
        while true {
            guard let fecha = calendario.date(byAdding: unidad.componente, value: k * n, to: referencia) else { return .distantFuture }
            if fecha > instante { return fecha }
            k += 1
        }
    }
}
