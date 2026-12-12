import MotorDePautas
import SwiftData
import SwiftUI

/// Datos editables de cada medicamento de la alternancia.
struct DatosEditables {
    var nombre = ""
    var dosis = ""
    var tipoAviso: TipoAviso = .notificacion
}

/// Alta y edición de una alternancia (RF-10–15).
struct FormularioAlternancia: View {
    enum Modo {
        case nueva
        case editar(Alternancia)
    }

    let modo: Modo
    /// RF-14: se llama con el medicamento que se queda sin pauta.
    let alQuitar: (Medicamento) -> Void
    let alReprogramar: (Alternancia) -> Void

    @Environment(EntornoApp.self) private var entorno
    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar
    @Query private var todos: [Medicamento]

    @State private var datos: [DatosEditables]
    @State private var intervaloHoras: Int
    @State private var referencia: Date
    @State private var ordenQueEmpieza: Int
    @State private var errores: [Int: [ErrorDeValidacion]] = [:]
    @State private var erroresGenerales: [ErrorDeValidacion] = []
    @State private var aQuitar: Int?
    @State private var confirmarBorrado = false
    private let ahora: Date

    init(modo: Modo, alQuitar: @escaping (Medicamento) -> Void, alReprogramar: @escaping (Alternancia) -> Void, ahora: Date = .now) {
        self.modo = modo
        self.alQuitar = alQuitar
        self.alReprogramar = alReprogramar
        self.ahora = ahora
        let calendario = Calendario.deAvisos()
        switch modo {
        case .nueva:
            _datos = State(initialValue: [DatosEditables(), DatosEditables()])
            _intervaloHoras = State(initialValue: 4)
            _referencia = State(initialValue: truncarAlMinuto(ahora, calendario: calendario))
            _ordenQueEmpieza = State(initialValue: 0)
        case .editar(let alternancia):
            _datos = State(initialValue: alternancia.ordenados.map {
                DatosEditables(nombre: $0.nombre, dosis: $0.dosis ?? "", tipoAviso: $0.tipoAviso)
            })
            _intervaloHoras = State(initialValue: alternancia.intervaloHoras)
            // RF-7: se propone la próxima toma y el medicamento al que le toca.
            let propuesta = Reprogramacion.referenciaPropuesta(de: alternancia.pauta, ahora: ahora)
            _referencia = State(initialValue: propuesta.instante)
            _ordenQueEmpieza = State(initialValue: propuesta.orden)
        }
    }

    private var alternanciaExistente: Alternancia? {
        if case .editar(let a) = modo { a } else { nil }
    }

    var body: some View {
        NavigationStack {
            Form {
                ForEach(0..<2, id: \.self) { indice in
                    Section(indice == 0 ? "alternancia.primerMedicamento" : "alternancia.segundoMedicamento") {
                        TextField("medicamento.nombre", text: $datos[indice].nombre)
                        TextField("medicamento.dosis", text: $datos[indice].dosis)
                        Picker("medicamento.tipoAviso", selection: $datos[indice].tipoAviso) {
                            Label("tipoAviso.notificacion", systemImage: "bell.fill").tag(TipoAviso.notificacion)
                            Label("tipoAviso.alarma", systemImage: "alarm.fill").tag(TipoAviso.alarma)
                        }
                        ForEach(errores[indice] ?? [], id: \.self) { error in
                            Text(verbatimNombre: Textos.error(error, calendario: entorno.calendario))
                                .font(.footnote).foregroundStyle(.red)
                        }
                        if alternanciaExistente != nil {
                            Button("alternancia.quitar", role: .destructive) { aQuitar = indice }
                        }
                    }
                    .listRowBackground(Paleta.tarjeta.color)
                }
                Section("pauta.seccion") {
                    Stepper(value: $intervaloHoras, in: Validacion.rangoAlternancia) {
                        Text("alternancia.intervalo \(intervaloHoras)")
                    }
                    DatePicker(selection: $referencia,
                               in: Validacion.rangoDeReferencia(deAlternancia: intervaloHoras, ahora: ahora),
                               displayedComponents: [.date, .hourAndMinute]) {
                        Text(alternanciaExistente == nil ? "pauta.primeraToma" : "pauta.proximaToma")
                    }
                    Picker("alternancia.leToca", selection: $ordenQueEmpieza) {
                        Text(verbatimNombre: nombreVisible(0)).tag(0)
                        Text(verbatimNombre: nombreVisible(1)).tag(1)
                    }
                    ForEach(erroresGenerales, id: \.self) { error in
                        Text(verbatimNombre: Textos.error(error, calendario: entorno.calendario))
                            .font(.footnote).foregroundStyle(.red)
                    }
                }
                .listRowBackground(Paleta.tarjeta.color)
                if let alternancia = alternanciaExistente {
                    Section {
                        Button("accion.reprogramar", systemImage: "clock.arrow.circlepath") {
                            cerrar()
                            alReprogramar(alternancia)
                        }
                        Button("accion.eliminarAlternancia", role: .destructive) { confirmarBorrado = true }
                    }
                    .listRowBackground(Paleta.tarjeta.color)
                }
            }
            .navigationTitle(alternanciaExistente == nil ? "titulo.nuevaAlternancia" : "titulo.editarAlternancia")
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background(Paleta.fondo.color)
            .tint(Paleta.principal.color)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("accion.cancelar") { cerrar() } }
                ToolbarItem(placement: .confirmationAction) { Button("accion.guardar", action: guardar) }
            }
            .confirmationDialog("confirmar.quitar.titulo", isPresented: hayQueQuitar, titleVisibility: .visible) {
                Button("accion.quitar", role: .destructive) { if let aQuitar { quitar(aQuitar) } }
            } message: {
                if let aQuitar {
                    Text("confirmar.quitar.mensaje \(nombreVisible(aQuitar)) \(nombreVisible(1 - aQuitar))")
                }
            }
            .confirmationDialog("confirmar.eliminarAlternancia.titulo", isPresented: $confirmarBorrado, titleVisibility: .visible) {
                Button("accion.eliminar", role: .destructive, action: eliminar)
            } message: {
                Text("confirmar.eliminarAlternancia.mensaje \(nombreVisible(0)) \(nombreVisible(1))")
            }
        }
    }

    private func nombreVisible(_ indice: Int) -> String {
        let nombre = Validacion.normalizarNombre(datos[indice].nombre)
        return nombre.isEmpty ? String(localized: indice == 0 ? "alternancia.primerMedicamento" : "alternancia.segundoMedicamento") : nombre
    }

    private var hayQueQuitar: Binding<Bool> {
        Binding(get: { aQuitar != nil }, set: { if !$0 { aQuitar = nil } })
    }

    private func guardar() {
        let calendario = entorno.calendario
        let ahoraReal = entorno.reloj.ahora()
        let propios = Set(alternanciaExistente?.medicamentos.map(\.id) ?? [])
        let otros = todos.filter { !propios.contains($0.id) }.map(\.nombre)
        var nuevos: [Int: [ErrorDeValidacion]] = [:]
        for indice in 0..<2 {
            let resultado = Validacion.validarDatos(nombre: datos[indice].nombre,
                                                    dosis: Validacion.normalizarNombre(datos[indice].dosis), otrosNombres: otros, locale: .autoupdatingCurrent)
            if !resultado.isEmpty { nuevos[indice] = resultado }
        }
        let pauta = PautaAlternancia(intervaloHoras: intervaloHoras,
                                     referencia: truncarAlMinuto(referencia, calendario: calendario),
                                     ordenQueEmpieza: ordenQueEmpieza)
        errores = nuevos
        erroresGenerales = Validacion.validarAlternancia(pauta, nombres: datos.map(\.nombre), ahora: ahoraReal, locale: .autoupdatingCurrent)
        guard errores.isEmpty, erroresGenerales.isEmpty else { return }

        let alternancia: Alternancia
        var medicamentos: [Medicamento]
        if let existente = alternanciaExistente {
            alternancia = existente
            medicamentos = existente.ordenados
        } else {
            alternancia = Alternancia(intervaloHoras: intervaloHoras, referencia: pauta.referencia, ordenQueEmpieza: ordenQueEmpieza, creado: ahoraReal)
            contexto.insert(alternancia)
            medicamentos = (0..<2).map { _ in Medicamento(nombre: "", dosis: nil, tipoAviso: .notificacion, creado: ahoraReal) }
            medicamentos.forEach(contexto.insert)
        }
        alternancia.pauta = pauta
        for (indice, medicamento) in medicamentos.enumerated() {
            let dosis = Validacion.normalizarNombre(datos[indice].dosis)
            medicamento.nombre = Validacion.normalizarNombre(datos[indice].nombre)
            medicamento.dosis = dosis.isEmpty ? nil : dosis
            medicamento.tipoAviso = datos[indice].tipoAviso
            medicamento.unir(a: alternancia, orden: indice)
        }
        try? contexto.save()
        Task { await entorno.replanificador.replanificar() }
        cerrar()
    }

    /// RF-14: borra ese medicamento y la alternancia; el otro se queda pendiente de pauta.
    private func quitar(_ indice: Int) {
        guard let alternancia = alternanciaExistente else { return }
        let ordenados = alternancia.ordenados
        guard ordenados.count == 2 else { return }
        let quitado = ordenados[indice]
        let otro = ordenados[1 - indice]
        otro.alternancia = nil
        alternancia.medicamentos = [quitado]
        contexto.delete(alternancia)
        try? contexto.save()
        Task { await entorno.replanificador.replanificar() }
        alQuitar(otro)
        cerrar()
    }

    private func eliminar() {
        guard let alternancia = alternanciaExistente else { return }
        contexto.delete(alternancia)
        try? contexto.save()
        Task { await entorno.replanificador.replanificar() }
        cerrar()
    }
}
