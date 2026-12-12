import MotorDePautas
import SwiftUI

/// Tipos de pauta que se pueden elegir para un medicamento suelto.
enum TipoPautaEditable: String, CaseIterable, Identifiable {
    case diaria, cadaHoras, cadaPeriodo
    var id: String { rawValue }
}

/// Estado editable de una pauta (RF-3–6).
struct EstadoPauta {
    var tipo: TipoPautaEditable = .diaria
    var horas: [Date] = []
    var cadaHoras = 8
    var cadaPeriodo = 1
    var unidad: UnidadPeriodo = .dias
    var referencia: Date

    init(ahora: Date, calendario: Calendar) {
        referencia = truncarAlMinuto(ahora, calendario: calendario)
        horas = [calendario.date(bySettingHour: 9, minute: 0, second: 0, of: ahora) ?? ahora]
    }

    init(pauta: Pauta, ahora: Date, calendario: Calendar) {
        self.init(ahora: ahora, calendario: calendario)
        // RF-7: se propone la próxima toma como referencia.
        if let propuesta = Reprogramacion.referenciaPropuesta(de: pauta, ahora: ahora, calendario: calendario) {
            referencia = propuesta
        }
        switch pauta {
        case .diaria(let lista):
            tipo = .diaria
            horas = lista.sorted().compactMap {
                calendario.date(bySettingHour: $0.hora, minute: $0.minuto, second: 0, of: ahora)
            }
        case .cadaHoras(let n, _):
            tipo = .cadaHoras
            cadaHoras = n
        case .cadaPeriodo(let n, let unidad, _):
            tipo = .cadaPeriodo
            cadaPeriodo = n
            self.unidad = unidad
        }
    }

    func pauta(calendario: Calendar) -> Pauta {
        let referencia = truncarAlMinuto(self.referencia, calendario: calendario)
        switch tipo {
        case .diaria:
            return .diaria(horas: horas.map {
                let c = calendario.dateComponents([.hour, .minute], from: $0)
                return HoraDelDia(hora: c.hour ?? 0, minuto: c.minute ?? 0)
            })
        case .cadaHoras:
            return .cadaHoras(n: cadaHoras, referencia: referencia)
        case .cadaPeriodo:
            return .cadaPeriodo(n: cadaPeriodo, unidad: unidad, referencia: referencia)
        }
    }
}

struct EditorDePauta: View {
    @Binding var estado: EstadoPauta
    let ahora: Date
    let calendario: Calendar
    /// En edición, la referencia es la próxima toma (RF-7); en el alta, la primera.
    let esEdicion: Bool

    var body: some View {
        Section("pauta.seccion") {
            Picker("pauta.tipo", selection: $estado.tipo) {
                Text("pauta.tipo.diaria").tag(TipoPautaEditable.diaria)
                Text("pauta.tipo.cadaHoras").tag(TipoPautaEditable.cadaHoras)
                Text("pauta.tipo.cadaPeriodo").tag(TipoPautaEditable.cadaPeriodo)
            }
            .pickerStyle(.menu)

            switch estado.tipo {
            case .diaria:
                ForEach($estado.horas.indices, id: \.self) { indice in
                    DatePicker("pauta.hora \(indice + 1)", selection: $estado.horas[indice], displayedComponents: .hourAndMinute)
                }
                .onDelete { estado.horas.remove(atOffsets: $0) }
                if estado.horas.count < Validacion.maximoHorasDiarias {
                    Button("pauta.anadirHora", systemImage: "plus.circle") {
                        let ultima = estado.horas.last ?? ahora
                        estado.horas.append(ultima.addingTimeInterval(3600))
                    }
                }
            case .cadaHoras:
                Stepper(value: $estado.cadaHoras, in: Validacion.rangoCadaHoras) {
                    Text("pauta.cadaHoras \(estado.cadaHoras)")
                }
                selectorDeReferencia
            case .cadaPeriodo:
                Stepper(value: $estado.cadaPeriodo, in: Validacion.rangoPeriodo) {
                    // Frase completa con la unidad elegida (spec 004, RF-6b).
                    Text(verbatimNombre: Textos.cadaPeriodo(estado.cadaPeriodo, estado.unidad))
                }
                Picker("pauta.unidad", selection: $estado.unidad) {
                    Text("unidad.dias").tag(UnidadPeriodo.dias)
                    Text("unidad.semanas").tag(UnidadPeriodo.semanas)
                    Text("unidad.meses").tag(UnidadPeriodo.meses)
                }
                selectorDeReferencia
            }
        }
        .listRowBackground(Paleta.tarjeta.color)
    }

    @ViewBuilder
    private var selectorDeReferencia: some View {
        let rango = Validacion.rangoDeReferencia(de: estado.pauta(calendario: calendario), ahora: ahora, calendario: calendario)
        if let rango {
            DatePicker(selection: $estado.referencia, in: rango, displayedComponents: [.date, .hourAndMinute]) {
                Text(esEdicion ? "pauta.proximaToma" : "pauta.primeraToma")
            }
        }
    }
}
