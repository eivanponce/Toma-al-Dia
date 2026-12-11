import MotorDePautas
import SwiftUI

/// RF-29–32: indicar a qué hora toca la próxima toma (y de qué medicamento, en una alternancia).
struct VistaReprogramar: View {
    enum Objetivo {
        case medicamento(Medicamento)
        case alternancia(Alternancia)
    }

    let objetivo: Objetivo

    @Environment(EntornoApp.self) private var entorno
    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar
    @State private var fecha: Date
    @State private var orden: Int
    private let ahora: Date

    init(objetivo: Objetivo, ahora: Date = .now) {
        self.objetivo = objetivo
        self.ahora = ahora
        let calendario = Calendar.autoupdatingCurrent
        // RF-30: el minuto actual ya puesto.
        _fecha = State(initialValue: truncarAlMinuto(ahora, calendario: calendario))
        if case .alternancia(let alternancia) = objetivo {
            _orden = State(initialValue: Reprogramacion.referenciaPropuesta(de: alternancia.pauta, ahora: ahora).orden)
        } else {
            _orden = State(initialValue: 0)
        }
    }

    private var rango: ClosedRange<Date>? {
        switch objetivo {
        case .medicamento(let medicamento):
            guard let pauta = medicamento.pauta else { return nil }
            return Validacion.rangoDeReferencia(de: pauta, ahora: ahora, calendario: entorno.calendario)
        case .alternancia(let alternancia):
            return Validacion.rangoDeReferencia(deAlternancia: alternancia.intervaloHoras, ahora: ahora)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    switch objetivo {
                    case .medicamento(let medicamento):
                        Text(verbatimNombre: medicamento.nombre).font(.headline)
                    case .alternancia(let alternancia):
                        Picker("reprogramar.leToca", selection: $orden) {
                            ForEach(Array(alternancia.ordenados.enumerated()), id: \.offset) { indice, medicamento in
                                Text(verbatimNombre: medicamento.nombre).tag(indice)
                            }
                        }
                        .pickerStyle(.inline)
                    }
                    if let rango {
                        DatePicker(selection: $fecha, in: rango, displayedComponents: [.date, .hourAndMinute]) {
                            Text("reprogramar.hora")
                        }
                    }
                } footer: {
                    Text("reprogramar.explicacion")
                }
                .listRowBackground(Paleta.tarjeta.color)
            }
            .navigationTitle("titulo.reprogramar")
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background(Paleta.fondo.color)
            .tint(Paleta.principal.color)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("accion.cancelar") { cerrar() } }
                ToolbarItem(placement: .confirmationAction) { Button("accion.guardar", action: guardar) }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func guardar() {
        let calendario = entorno.calendario
        switch objetivo {
        case .medicamento(let medicamento):
            guard let pauta = medicamento.pauta else { return }
            let nueva = Reprogramacion.reprogramar(pauta, nuevaReferencia: fecha, calendario: calendario)
            guard Validacion.validarPauta(nueva, ahora: entorno.reloj.ahora(), calendario: calendario).isEmpty else { return }
            medicamento.asignar(nueva)
        case .alternancia(let alternancia):
            alternancia.pauta = Reprogramacion.reprogramar(alternancia.pauta, nuevaReferencia: fecha, ordenQueToma: orden, calendario: calendario)
        }
        try? contexto.save()
        Task { await entorno.replanificador.replanificar() }
        cerrar()
    }
}
