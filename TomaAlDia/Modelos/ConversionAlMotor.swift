import Foundation
import MotorDePautas

typealias TipoAvisoMotor = MotorDePautas.TipoAviso

extension Medicamento {
    var tipoAviso: TipoAvisoMotor {
        get { TipoAvisoMotor(rawValue: tipoAvisoBruto) ?? .notificacion }
        set { tipoAvisoBruto = newValue.rawValue }
    }

    var tipoDePauta: TipoDePauta { TipoDePauta(rawValue: tipoPautaBruto) ?? .diaria }

    var estaEnAlternancia: Bool { tipoDePauta == .alternancia }

    var datos: DatosMedicamento {
        DatosMedicamento(id: id, nombre: nombre, dosis: dosis, tipo: tipoAviso)
    }

    /// Pauta propia. `nil` si está en una alternancia (o pendiente de pauta tras RF-14).
    var pauta: Pauta? {
        switch tipoDePauta {
        case .diaria:
            return .diaria(horas: horasDiarias.sorted().map { HoraDelDia(minutosDesdeMedianoche: $0) })
        case .cadaHoras:
            guard let referencia else { return nil }
            return .cadaHoras(n: intervalo, referencia: referencia)
        case .cadaPeriodo:
            guard let referencia else { return nil }
            return .cadaPeriodo(n: intervalo, unidad: UnidadPeriodo(rawValue: unidadBruta) ?? .dias, referencia: referencia)
        case .alternancia:
            return nil
        }
    }

    func asignar(_ pauta: Pauta) {
        alternancia = nil
        switch pauta {
        case .diaria(let horas):
            tipoPautaBruto = TipoDePauta.diaria.rawValue
            horasDiarias = horas.map(\.minutosDesdeMedianoche).sorted()
            referencia = nil
        case .cadaHoras(let n, let referencia):
            tipoPautaBruto = TipoDePauta.cadaHoras.rawValue
            intervalo = n
            self.referencia = referencia
        case .cadaPeriodo(let n, let unidad, let referencia):
            tipoPautaBruto = TipoDePauta.cadaPeriodo.rawValue
            intervalo = n
            unidadBruta = unidad.rawValue
            self.referencia = referencia
        }
    }

    func unir(a alternancia: Alternancia, orden: Int) {
        tipoPautaBruto = TipoDePauta.alternancia.rawValue
        ordenEnAlternancia = orden
        referencia = nil
        self.alternancia = alternancia
    }
}

extension Alternancia {
    var pauta: PautaAlternancia {
        get { PautaAlternancia(intervaloHoras: intervaloHoras, referencia: referencia, ordenQueEmpieza: ordenQueEmpieza) }
        set {
            intervaloHoras = newValue.intervaloHoras
            referencia = newValue.referencia
            ordenQueEmpieza = newValue.ordenQueEmpieza
        }
    }

    /// Los dos medicamentos en orden 0 y 1.
    var ordenados: [Medicamento] {
        medicamentos.sorted { $0.ordenEnAlternancia < $1.ordenEnAlternancia }
    }
}

enum Conversion {
    /// Todo lo que hay que planificar. Los medicamentos sin pauta válida se ignoran.
    static func entradas(medicamentos: [Medicamento], alternancias: [Alternancia]) -> [EntradaDePlan] {
        var resultado: [EntradaDePlan] = []
        for medicamento in medicamentos where !medicamento.estaEnAlternancia {
            if let pauta = medicamento.pauta { resultado.append(.medicamento(medicamento.datos, pauta)) }
        }
        for alternancia in alternancias {
            let ordenados = alternancia.ordenados
            guard ordenados.count == 2 else { continue }
            resultado.append(.alternancia(ordenados.map(\.datos), alternancia.pauta))
        }
        return resultado
    }
}
