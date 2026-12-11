import Foundation

/// Cómo avisa un medicamento.
public enum TipoAviso: String, Sendable, Codable, CaseIterable, Hashable {
    /// Respeta el modo silencio y la Concentración.
    case notificacion
    /// Suena como el despertador, aunque el iPhone esté en silencio.
    case alarma
}

/// Hora y minuto locales de una pauta diaria.
public struct HoraDelDia: Hashable, Comparable, Sendable, Codable {
    public var hora: Int
    public var minuto: Int

    public init(hora: Int, minuto: Int) {
        self.hora = hora
        self.minuto = minuto
    }

    /// Minutos transcurridos desde la medianoche (útil para guardar y ordenar).
    public var minutosDesdeMedianoche: Int { hora * 60 + minuto }

    public init(minutosDesdeMedianoche minutos: Int) {
        self.init(hora: minutos / 60, minuto: minutos % 60)
    }

    public static func < (a: HoraDelDia, b: HoraDelDia) -> Bool {
        a.minutosDesdeMedianoche < b.minutosDesdeMedianoche
    }
}

/// Unidad de las pautas "cada N días, semanas o meses".
public enum UnidadPeriodo: String, Sendable, Codable, CaseIterable, Hashable {
    case dias, semanas, meses

    var componente: Calendar.Component {
        switch self {
        case .dias: .day
        case .semanas: .weekOfYear
        case .meses: .month
        }
    }

    /// Duración máxima de una unidad, en segundos (para estimar por debajo).
    var segundosMaximos: TimeInterval {
        switch self {
        case .dias: 25 * 3600
        case .semanas: 7 * 24 * 3600 + 3600
        case .meses: 31 * 24 * 3600 + 3600
        }
    }
}

/// Pauta propia de un medicamento (las alternancias van aparte).
public enum Pauta: Equatable, Sendable, Hashable {
    /// De 1 a 12 horas fijas del día, todos los días.
    case diaria(horas: [HoraDelDia])
    /// Cada `n` horas reales desde la referencia.
    case cadaHoras(n: Int, referencia: Date)
    /// Cada `n` días, semanas o meses, a la hora local de la referencia.
    case cadaPeriodo(n: Int, unidad: UnidadPeriodo, referencia: Date)

    /// Hora de referencia (las pautas diarias no tienen).
    public var referencia: Date? {
        switch self {
        case .diaria: nil
        case .cadaHoras(_, let referencia), .cadaPeriodo(_, _, let referencia): referencia
        }
    }

    /// Las pautas diarias no se reprograman: se editan sus horas.
    public var admiteReprogramar: Bool { referencia != nil }
}

/// Dos medicamentos que se turnan cada `intervaloHoras`.
public struct PautaAlternancia: Equatable, Sendable, Hashable {
    public var intervaloHoras: Int
    public var referencia: Date
    /// Medicamento (0 o 1) que toma en la hora de referencia.
    public var ordenQueEmpieza: Int

    public init(intervaloHoras: Int, referencia: Date, ordenQueEmpieza: Int) {
        self.intervaloHoras = intervaloHoras
        self.referencia = referencia
        self.ordenQueEmpieza = ordenQueEmpieza
    }
}

/// Una toma de una alternancia: cuándo y a qué medicamento (0 o 1) le toca.
public struct TomaDeAlternancia: Equatable, Sendable, Hashable {
    public var instante: Date
    public var orden: Int

    public init(instante: Date, orden: Int) {
        self.instante = instante
        self.orden = orden
    }
}

/// Datos de un medicamento que necesita el motor para avisar.
public struct DatosMedicamento: Equatable, Sendable, Hashable, Identifiable {
    public var id: UUID
    public var nombre: String
    public var dosis: String?
    public var tipo: TipoAviso

    public init(id: UUID, nombre: String, dosis: String?, tipo: TipoAviso) {
        self.id = id
        self.nombre = nombre
        self.dosis = dosis
        self.tipo = tipo
    }
}

/// Quita los segundos (y fracciones) de una fecha: las tomas siempre caen en :00.
public func truncarAlMinuto(_ fecha: Date, calendario: Calendar) -> Date {
    let componentes = calendario.dateComponents([.era, .year, .month, .day, .hour, .minute], from: fecha)
    let sinSegundos = calendario.date(from: componentes) ?? fecha
    // En la hora repetida del cambio de horario, `date(from:)` puede devolver la otra ocurrencia.
    let diferencia = fecha.timeIntervalSince(sinSegundos)
    if diferencia < 0 || diferencia >= 60 {
        return Date(timeIntervalSinceReferenceDate: (fecha.timeIntervalSinceReferenceDate / 60).rounded(.down) * 60)
    }
    return sinSegundos
}
