import MotorDePautas
import SwiftData
import SwiftUI

/// Alta, edición y "rescate" (RF-14) de un medicamento suelto (RF-1–9).
struct FormularioMedicamento: View {
    enum Modo {
        case nuevo
        case editar(Medicamento)
        /// El otro medicamento de una alternancia rota: necesita una pauta o se borra.
        case rescate(Medicamento)
    }

    let modo: Modo
    let alReprogramar: (Medicamento) -> Void

    @Environment(EntornoApp.self) private var entorno
    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar
    @Query private var todos: [Medicamento]

    @State private var nombre = ""
    @State private var dosis = ""
    @State private var tipoAviso: TipoAviso = .notificacion
    @State private var pauta: EstadoPauta
    @State private var errores: [ErrorDeValidacion] = []
    @State private var confirmarBorrado = false
    private let ahora: Date

    init(modo: Modo, alReprogramar: @escaping (Medicamento) -> Void, ahora: Date = .now) {
        self.modo = modo
        self.alReprogramar = alReprogramar
        self.ahora = ahora
        let calendario = Calendario.deAvisos()
        switch modo {
        case .nuevo:
            _pauta = State(initialValue: EstadoPauta(ahora: ahora, calendario: calendario))
        case .editar(let medicamento), .rescate(let medicamento):
            _nombre = State(initialValue: medicamento.nombre)
            _dosis = State(initialValue: medicamento.dosis ?? "")
            _tipoAviso = State(initialValue: medicamento.tipoAviso)
            if let actual = medicamento.pauta {
                _pauta = State(initialValue: EstadoPauta(pauta: actual, ahora: ahora, calendario: calendario))
            } else {
                _pauta = State(initialValue: EstadoPauta(ahora: ahora, calendario: calendario))
            }
        }
    }

    private var medicamentoExistente: Medicamento? {
        switch modo {
        case .nuevo: nil
        case .editar(let m), .rescate(let m): m
        }
    }

    private var esRescate: Bool { if case .rescate = modo { true } else { false } }

    var body: some View {
        NavigationStack {
            Form {
                if esRescate {
                    Section { Text("rescate.explicacion \(nombre)") }
                    .listRowBackground(Paleta.tarjeta.color)
                }
                Section("medicamento.seccion") {
                    TextField("medicamento.nombre", text: $nombre)
                    errorDe([.nombreVacio, .nombreDemasiadoLargo, .nombreRepetido])
                    TextField("medicamento.dosis", text: $dosis)
                    errorDe([.dosisDemasiadoLarga])
                    Picker("medicamento.tipoAviso", selection: $tipoAviso) {
                        Label("tipoAviso.notificacion", systemImage: "bell.fill").tag(TipoAviso.notificacion)
                        Label("tipoAviso.alarma", systemImage: "alarm.fill").tag(TipoAviso.alarma)
                    }
                }
                .listRowBackground(Paleta.tarjeta.color)
                EditorDePauta(estado: $pauta, ahora: ahora, calendario: entorno.calendario,
                              esEdicion: medicamentoExistente != nil && !esRescate)
                erroresDePauta
                if case .editar(let medicamento) = modo {
                    Section {
                        if medicamento.pauta?.admiteReprogramar == true {
                            Button("accion.reprogramar", systemImage: "clock.arrow.circlepath") {
                                cerrar()
                                alReprogramar(medicamento)
                            }
                        }
                        Button("accion.eliminarMedicamento", role: .destructive) { confirmarBorrado = true }
                    }
                    .listRowBackground(Paleta.tarjeta.color)
                }
            }
            .navigationTitle(titulo)
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background(Paleta.fondo.color)
            .tint(Paleta.principal.color)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("accion.cancelar", action: cancelar)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("accion.guardar", action: guardar)
                }
            }
            .interactiveDismissDisabled(esRescate)
            .confirmationDialog("confirmar.eliminarMedicamento.titulo", isPresented: $confirmarBorrado, titleVisibility: .visible) {
                Button("accion.eliminar", role: .destructive, action: eliminar)
            } message: {
                Text("confirmar.eliminarMedicamento.mensaje \(nombre)")
            }
        }
    }

    private var titulo: LocalizedStringKey {
        switch modo {
        case .nuevo: "titulo.nuevoMedicamento"
        case .editar: "titulo.editarMedicamento"
        case .rescate: "titulo.rescate"
        }
    }

    @ViewBuilder
    private func errorDe(_ tipos: [ErrorDeValidacion]) -> some View {
        ForEach(errores.filter(tipos.contains), id: \.self) { error in
            Text(verbatimNombre: Textos.error(error, calendario: entorno.calendario))
                .font(.footnote).foregroundStyle(.red)
        }
    }

    @ViewBuilder
    private var erroresDePauta: some View {
        let datos: Set<ErrorDeValidacion> = [.nombreVacio, .nombreDemasiadoLargo, .nombreRepetido, .dosisDemasiadoLarga]
        let resto = errores.filter { !datos.contains($0) }
        if !resto.isEmpty {
            Section {
                ForEach(resto, id: \.self) { error in
                    Text(verbatimNombre: Textos.error(error, calendario: entorno.calendario))
                        .font(.footnote).foregroundStyle(.red)
                }
            }
            .listRowBackground(Paleta.tarjeta.color)
        }
    }

    private func guardar() {
        let calendario = entorno.calendario
        let ahoraReal = entorno.reloj.ahora()
        let otros = todos.filter { $0.id != medicamentoExistente?.id }.map(\.nombre)
        let nuevaPauta = pauta.pauta(calendario: calendario)
        let dosisLimpia = Validacion.normalizarNombre(dosis)
        errores = Validacion.validarDatos(nombre: nombre, dosis: dosisLimpia, otrosNombres: otros, locale: .autoupdatingCurrent)
            + Validacion.validarPauta(nuevaPauta, ahora: ahoraReal, calendario: calendario)
        guard errores.isEmpty else { return }

        let medicamento = medicamentoExistente
            ?? Medicamento(nombre: "", dosis: nil, tipoAviso: tipoAviso, creado: ahoraReal)
        if medicamentoExistente == nil { contexto.insert(medicamento) }
        medicamento.nombre = Validacion.normalizarNombre(nombre)
        medicamento.dosis = dosisLimpia.isEmpty ? nil : dosisLimpia
        medicamento.tipoAviso = tipoAviso
        medicamento.asignar(nuevaPauta)
        try? contexto.save()
        Task { await entorno.replanificador.replanificar() }
        cerrar()
    }

    private func cancelar() {
        // RF-14: si no se le da pauta al otro medicamento, también se borra.
        if case .rescate(let medicamento) = modo {
            contexto.delete(medicamento)
            try? contexto.save()
            Task { await entorno.replanificador.replanificar() }
        }
        cerrar()
    }

    private func eliminar() {
        guard let medicamento = medicamentoExistente else { return }
        contexto.delete(medicamento)
        try? contexto.save()
        Task { await entorno.replanificador.replanificar() }
        cerrar()
    }
}
