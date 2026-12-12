import Foundation

/// Lo que hay que planificar: un medicamento con su pauta o una alternancia.
public enum EntradaDePlan: Sendable, Equatable {
    case medicamento(DatosMedicamento, Pauta)
    /// Exactamente dos medicamentos; el orden 0 y 1 corresponde a `PautaAlternancia.ordenQueEmpieza`.
    case alternancia([DatosMedicamento], PautaAlternancia)
}

/// Un aviso que hay que programar: uno por minuto y tipo, con todos sus medicamentos.
public struct AvisoPlanificado: Equatable, Sendable, Hashable {
    public var instante: Date
    public var tipo: TipoAviso
    public var medicamentos: [DatosMedicamento]

    public init(instante: Date, tipo: TipoAviso, medicamentos: [DatosMedicamento]) {
        self.instante = instante
        self.tipo = tipo
        self.medicamentos = medicamentos
    }
}

public struct PlanDeAvisos: Equatable, Sendable {
    public var avisos: [AvisoPlanificado]
    /// Hora del aviso "Abre TomaAlDia…" (RF-28).
    public var recordatorio: Date?
    /// Tipos que no caben enteros en el horizonte por el máximo del iPhone.
    public var recortados: Set<TipoAviso>
}

public enum Planificador {
    public static let horizonte: TimeInterval = 7 * 24 * 3600
    /// 64 notificaciones pendientes como máximo en iOS: una se reserva para el recordatorio.
    public static let maximos: [TipoAviso: Int] = [.notificacion: 63, .alarma: 64]

    public static func planificar(entradas: [EntradaDePlan], ahora: Date, calendario: Calendar,
                                  horizonte: TimeInterval = horizonte,
                                  maximos: [TipoAviso: Int] = maximos,
                                  locale: Locale = Validacion.localePorDefecto) -> PlanDeAvisos {
        let fin = ahora.addingTimeInterval(horizonte)
        var tomas: [(instante: Date, medicamento: DatosMedicamento)] = []
        for entrada in entradas {
            switch entrada {
            case .medicamento(let datos, let pauta):
                for instante in CalculadoraDeTomas.tomas(de: pauta, despuesDe: ahora, hasta: fin, calendario: calendario) {
                    tomas.append((instante, datos))
                }
            case .alternancia(let medicamentos, let pauta):
                guard medicamentos.count == 2 else { continue }
                for toma in CalculadoraDeTomas.tomas(de: pauta, despuesDe: ahora, hasta: fin) {
                    tomas.append((toma.instante, medicamentos[toma.orden]))
                }
            }
        }

        // Agrupar por minuto y tipo.
        struct Clave: Hashable { let instante: Date; let tipo: TipoAviso }
        let grupos = Dictionary(grouping: tomas) { Clave(instante: truncarAlMinuto($0.instante, calendario: calendario), tipo: $0.medicamento.tipo) }
        let todos = grupos.map { clave, tomas in
            AvisoPlanificado(instante: clave.instante, tipo: clave.tipo,
                             // Orden alfabético según el idioma (spec 004, RF-6c).
                             medicamentos: tomas.map(\.medicamento).sorted {
                                 $0.nombre.compare($1.nombre, options: [.caseInsensitive], range: nil, locale: locale) == .orderedAscending
                             })
        }.sorted { ($0.instante, $0.tipo == .notificacion ? 0 : 1) < ($1.instante, $1.tipo == .notificacion ? 0 : 1) }

        // Aplicar el máximo de cada tipo.
        var cuenta: [TipoAviso: Int] = [:]
        var recortados: Set<TipoAviso> = []
        var avisos: [AvisoPlanificado] = []
        for aviso in todos {
            let usados = cuenta[aviso.tipo, default: 0]
            if usados < maximos[aviso.tipo, default: .max] {
                avisos.append(aviso)
                cuenta[aviso.tipo] = usados + 1
            } else {
                recortados.insert(aviso.tipo)
            }
        }
        return PlanDeAvisos(avisos: avisos, recordatorio: recordatorio(avisos: avisos, recortados: recortados), recortados: recortados)
    }

    /// RF-28: último aviso del tipo que antes se agota o, si ninguno se agota, último aviso.
    public static func recordatorio(avisos: [AvisoPlanificado], recortados: Set<TipoAviso>) -> Date? {
        guard !avisos.isEmpty else { return nil }
        let finales = recortados.compactMap { tipo in avisos.filter { $0.tipo == tipo }.map(\.instante).max() }
        if let primero = finales.min() { return primero }
        return avisos.map(\.instante).max()
    }
}
