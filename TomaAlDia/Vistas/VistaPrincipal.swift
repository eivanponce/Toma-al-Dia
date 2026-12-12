import MotorDePautas
import SwiftData
import SwiftUI

/// Hojas que se pueden abrir desde la pantalla principal.
enum Hoja: Identifiable {
    case nuevoMedicamento
    case editarMedicamento(Medicamento)
    case rescate(Medicamento)
    case nuevaAlternancia
    case editarAlternancia(Alternancia)
    case reprogramarMedicamento(Medicamento)
    case reprogramarAlternancia(Alternancia)
    case propinas

    var id: String {
        switch self {
        case .nuevoMedicamento: "nuevoMedicamento"
        case .editarMedicamento(let m): "editar-\(m.id)"
        case .rescate(let m): "rescate-\(m.id)"
        case .nuevaAlternancia: "nuevaAlternancia"
        case .editarAlternancia(let a): "editarAlternancia-\(a.id)"
        case .reprogramarMedicamento(let m): "reprogramar-\(m.id)"
        case .reprogramarAlternancia(let a): "reprogramarAlternancia-\(a.id)"
        case .propinas: "propinas"
        }
    }
}

/// Pantalla principal: lista de medicamentos y alternancias (RF-25, RF-29, RF-33–35).
struct VistaPrincipal: View {
    @Environment(EntornoApp.self) private var entorno
    @Environment(\.modelContext) private var contexto
    @Environment(\.openURL) private var abrirURL
    @Query(sort: \Medicamento.creado) private var medicamentos: [Medicamento]
    @Query(sort: \Alternancia.creado) private var alternancias: [Alternancia]
    @State private var hoja: Hoja?
    @State private var rescatePendiente: Medicamento?
    @State private var medicamentoABorrar: Medicamento?
    @State private var alternanciaABorrar: Alternancia?
    // Spec 003 (C2): animación de arranque.
    @State private var marcoLogoCabecera: CGRect = .zero
    @State private var opacidadLogoArranque: Double = 1
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @Environment(\.scenePhase) private var fase
    @State private var logoEnCabecera = Arranque.yaMostrado
    @State private var contenidoVisible = Arranque.yaMostrado
    @State private var animandoArranque = !Arranque.yaMostrado

    private var sueltos: [Medicamento] { medicamentos.filter { !$0.estaEnAlternancia && $0.pauta != nil } }

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { _ in
                contenido(ahora: entorno.reloj.ahora())
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .opacity(contenidoVisible ? 1 : 0)
            }
            // Spec 003 (C4): fondo y color principal de la paleta (RF-8, RF-10, RF-11).
            .scrollContentBackground(.hidden)
            .background(Paleta.fondo.color)
            // Spec 003 (C3): cabecera propia, fija arriba; la lista pasa por debajo (RF-6, RF-7).
            .safeAreaBar(edge: .top) {
                Cabecera(alNuevoMedicamento: { hoja = .nuevoMedicamento },
                         alNuevaAlternancia: { hoja = .nuevaAlternancia },
                         logoVisible: !animandoArranque || opacidadLogoArranque == 0,
                         textosVisibles: contenidoVisible,
                         alMedirLogo: { marcoLogoCabecera = $0 })
            }
            // Spec 005 (RF-1): línea fija abajo; aparece con el fundido del arranque.
            .safeAreaBar(edge: .bottom) {
                LineaDePropinas(haInvitado: entorno.propinas.haInvitado) { hoja = .propinas }
                    .opacity(contenidoVisible ? 1 : 0)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(Paleta.principal.color)
        .overlay {
            if animandoArranque {
                CapaDeArranque(destino: marcoLogoCabecera, enCabecera: logoEnCabecera, opacidadLogo: opacidadLogoArranque)
            }
        }
        .onAppear(perform: empezarArranque)
        #if DEBUG
        .task { await abrirModoCaptura() }
        #endif
        .onChange(of: fase) { _, nueva in
            // RF-16: si la app pasa a segundo plano a mitad, al volver se ve el estado final.
            if nueva == .background, animandoArranque { terminarArranque(animado: false) }
        }
        .sheet(item: $hoja, onDismiss: abrirRescatePendiente) { hoja in
            vista(para: hoja)
        }
        .confirmationDialog("confirmar.eliminarMedicamento.titulo", isPresented: hayMedicamentoABorrar, titleVisibility: .visible,
                            presenting: medicamentoABorrar) { medicamento in
            Button("accion.eliminar", role: .destructive) { eliminar(medicamento) }
        } message: { medicamento in
            Text("confirmar.eliminarMedicamento.mensaje \(medicamento.nombre)")
        }
        .confirmationDialog("confirmar.eliminarAlternancia.titulo", isPresented: hayAlternanciaABorrar, titleVisibility: .visible,
                            presenting: alternanciaABorrar) { alternancia in
            Button("accion.eliminar", role: .destructive) { eliminar(alternancia) }
        } message: { alternancia in
            Text("confirmar.eliminarAlternancia.mensaje \(Textos.lista(alternancia.ordenados.map(\.datos)))")
        }
    }

    @ViewBuilder
    private func contenido(ahora: Date) -> some View {
        if sueltos.isEmpty && alternancias.isEmpty {
            ContentUnavailableView {
                Label("vacio.titulo", systemImage: "pills")
                    .foregroundStyle(Paleta.texto.color)
            } description: {
                Text("vacio.descripcion")
                    .foregroundStyle(Paleta.textoSecundario.color)
            } actions: {
                Button("accion.nuevoMedicamento") { hoja = .nuevoMedicamento }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(Paleta.sobrePrincipal.color)
                Button("accion.nuevaAlternancia") { hoja = .nuevaAlternancia }
            }
        } else {
            List {
                AvisoDePermisos(medicamentos: medicamentos.filter { $0.pauta != nil || $0.alternancia != nil })
                if !sueltos.isEmpty {
                    Section {
                        ForEach(sueltos) { medicamento in
                            Button { hoja = .editarMedicamento(medicamento) } label: {
                                FilaMedicamento(medicamento: medicamento, ahora: ahora, calendario: entorno.calendario)
                            }
                            .tint(Paleta.texto.color)
                            .swipeActions {
                                Button("accion.eliminar", role: .destructive) { medicamentoABorrar = medicamento }
                                if medicamento.pauta?.admiteReprogramar == true {
                                    Button("accion.reprogramar") { hoja = .reprogramarMedicamento(medicamento) }
                                        .tint(Paleta.accionDeslizar)
                                }
                            }
                        }
                    } header: {
                        Text("lista.medicamentos").foregroundStyle(Paleta.textoSecundario.color)
                    }
                    .listRowBackground(Paleta.tarjeta.color)
                }
                if !alternancias.isEmpty {
                    Section {
                        ForEach(alternancias) { alternancia in
                            Button { hoja = .editarAlternancia(alternancia) } label: {
                                FilaAlternancia(alternancia: alternancia, ahora: ahora, calendario: entorno.calendario)
                            }
                            .tint(Paleta.texto.color)
                            .swipeActions {
                                Button("accion.eliminar", role: .destructive) { alternanciaABorrar = alternancia }
                                Button("accion.reprogramar") { hoja = .reprogramarAlternancia(alternancia) }
                                    .tint(Paleta.accionDeslizar)
                            }
                        }
                    } header: {
                        Text("lista.alternancias").foregroundStyle(Paleta.textoSecundario.color)
                    }
                    .listRowBackground(Paleta.tarjeta.color)
                }
            }
        }
    }

    @ViewBuilder
    private func vista(para hoja: Hoja) -> some View {
        switch hoja {
        case .nuevoMedicamento:
            FormularioMedicamento(modo: .nuevo, alReprogramar: { _ in })
        case .editarMedicamento(let medicamento):
            FormularioMedicamento(modo: .editar(medicamento), alReprogramar: reprogramarDespues)
        case .rescate(let medicamento):
            FormularioMedicamento(modo: .rescate(medicamento), alReprogramar: { _ in })
        case .nuevaAlternancia:
            FormularioAlternancia(modo: .nueva, alQuitar: { _ in }, alReprogramar: { _ in })
        case .editarAlternancia(let alternancia):
            FormularioAlternancia(modo: .editar(alternancia),
                                  alQuitar: { otro in rescatePendiente = otro },
                                  alReprogramar: { alternancia in siguiente = .reprogramarAlternancia(alternancia) })
        case .reprogramarMedicamento(let medicamento):
            VistaReprogramar(objetivo: .medicamento(medicamento))
        case .reprogramarAlternancia(let alternancia):
            VistaReprogramar(objetivo: .alternancia(alternancia))
        case .propinas:
            HojaDePropinas(modelo: entorno.propinas)
        }
    }

    /// RF-13 a RF-15: solo en el arranque en frío; con «Reducir movimiento», un fundido.
    private func empezarArranque() {
        guard !Arranque.yaMostrado else { return }
        Arranque.yaMostrado = true
        Task { @MainActor in
            // Pausa con el logo en el centro: además da tiempo a que la cabecera se coloque y se mida
            // (al aparecer la vista su marco todavía no existe).
            try? await Task.sleep(for: .seconds(Arranque.espera))
            guard animandoArranque else { return } // la app pasó a segundo plano (RF-16)
            if reducirMovimiento || marcoLogoCabecera == .zero {
                // RF-15 (o sin destino medido): el logo no se desplaza; se desvanece y aparece la pantalla.
                withAnimation(.easeOut(duration: Arranque.fundidoReducido)) {
                    opacidadLogoArranque = 0
                    contenidoVisible = true
                } completion: { terminarArranque(animado: true) }
            } else {
                // RF-13: desplazamiento del logo a la cabecera y fundido final del contenido.
                withAnimation(.smooth(duration: Arranque.desplazamiento)) {
                    logoEnCabecera = true
                } completion: {
                    withAnimation(.easeIn(duration: Arranque.fundidoContenido)) {
                        contenidoVisible = true
                    } completion: { terminarArranque(animado: true) }
                }
            }
        }
    }

    private func terminarArranque(animado: Bool) {
        guard animandoArranque else { return }
        if !animado {
            var transaccion = Transaction()
            transaccion.disablesAnimations = true
            withTransaction(transaccion) {
                logoEnCabecera = true
                contenidoVisible = true
            }
        }
        animandoArranque = false
        // RF-17: los permisos del primer arranque se piden al terminar la animación.
        Task { await entorno.arranqueTerminado() }
    }

    #if DEBUG
    /// Spec 006 (RF-9): abre la pantalla de la captura cuando ha terminado la animación de arranque.
    private func abrirModoCaptura() async {
        guard ModoCaptura.formulario || ModoCaptura.propinas else { return }
        try? await Task.sleep(for: .seconds(Arranque.duracionTotal + 0.4))
        if ModoCaptura.formulario, let medicamento = sueltos.first(where: { $0.pauta?.admiteReprogramar == true }) {
            hoja = .editarMedicamento(medicamento)
        } else if ModoCaptura.propinas {
            hoja = .propinas
        }
    }
    #endif

    /// Hoja que se abre al cerrar la actual (rescate de RF-14 o reprogramar desde la edición).
    @State private var siguiente: Hoja?

    private func reprogramarDespues(_ medicamento: Medicamento) {
        siguiente = .reprogramarMedicamento(medicamento)
    }

    private func abrirRescatePendiente() {
        if let medicamento = rescatePendiente {
            rescatePendiente = nil
            hoja = .rescate(medicamento)
        } else if let proxima = siguiente {
            siguiente = nil
            hoja = proxima
        }
    }

    private var hayMedicamentoABorrar: Binding<Bool> {
        Binding(get: { medicamentoABorrar != nil }, set: { if !$0 { medicamentoABorrar = nil } })
    }

    private var hayAlternanciaABorrar: Binding<Bool> {
        Binding(get: { alternanciaABorrar != nil }, set: { if !$0 { alternanciaABorrar = nil } })
    }

    private func eliminar(_ medicamento: Medicamento) {
        contexto.delete(medicamento)
        try? contexto.save()
        Task { await entorno.replanificador.replanificar() }
    }

    private func eliminar(_ alternancia: Alternancia) {
        contexto.delete(alternancia)
        try? contexto.save()
        Task { await entorno.replanificador.replanificar() }
    }
}

/// RF-25: aviso de permisos que faltan, con acceso a Ajustes.
struct AvisoDePermisos: View {
    @Environment(EntornoApp.self) private var entorno
    @Environment(\.openURL) private var abrirURL
    let medicamentos: [Medicamento]

    var body: some View {
        let afectados = medicamentos.filter {
            ($0.tipoAviso == .notificacion && !entorno.permisos.notificacionesConcedidas)
                || ($0.tipoAviso == .alarma && !entorno.permisos.alarmasConcedidas)
        }
        if !afectados.isEmpty {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label("permisos.titulo", systemImage: "exclamationmark.triangle.fill")
                        .font(.headline)
                        .foregroundStyle(Paleta.alarma.color)
                    Text("permisos.mensaje \(Textos.lista(afectados.map(\.datos)))")
                        .foregroundStyle(Paleta.texto.color)
                    Button("permisos.abrirAjustes") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { abrirURL(url) }
                    }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(Paleta.sobrePrincipal.color)
                }
                .padding(.vertical, 4)
            }
            .listRowBackground(Paleta.tarjeta.color)
        }
    }
}

struct IconoTipoAviso: View {
    let tipo: TipoAviso

    var body: some View {
        switch tipo {
        case .notificacion:
            Image(systemName: "bell.fill").foregroundStyle(Paleta.principal.color)
                .accessibilityLabel(Text("tipoAviso.notificacion"))
        case .alarma:
            Image(systemName: "alarm.fill").foregroundStyle(Paleta.alarma.color)
                .accessibilityLabel(Text("tipoAviso.alarma"))
        }
    }
}

struct FilaMedicamento: View {
    let medicamento: Medicamento
    let ahora: Date
    let calendario: Calendar

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatimNombre: medicamento.nombre).font(.headline).foregroundStyle(Paleta.texto.color)
                if let dosis = medicamento.dosis, !dosis.isEmpty {
                    Text(verbatimNombre: dosis).foregroundStyle(Paleta.textoSecundario.color)
                }
                Spacer()
                IconoTipoAviso(tipo: medicamento.tipoAviso)
            }
            if let pauta = medicamento.pauta {
                Text(verbatimNombre: Textos.descripcion(pauta, calendario: calendario))
                    .font(.subheadline).foregroundStyle(Paleta.textoSecundario.color)
                let proxima = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: ahora, calendario: calendario)
                Text("lista.proxima \(Textos.momento(proxima, ahora: ahora, calendario: calendario))")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Paleta.principal.color)
            }
        }
        .padding(.vertical, 2)
    }
}

struct FilaAlternancia: View {
    let alternancia: Alternancia
    let ahora: Date
    let calendario: Calendar

    var body: some View {
        let ordenados = alternancia.ordenados
        VStack(alignment: .leading, spacing: 4) {
            ForEach(ordenados) { medicamento in
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatimNombre: medicamento.nombre).font(.headline).foregroundStyle(Paleta.texto.color)
                    if let dosis = medicamento.dosis, !dosis.isEmpty {
                        Text(verbatimNombre: dosis).foregroundStyle(Paleta.textoSecundario.color)
                    }
                    Spacer()
                    IconoTipoAviso(tipo: medicamento.tipoAviso)
                }
            }
            Text(verbatimNombre: Textos.descripcionAlternancia(intervaloHoras: alternancia.intervaloHoras))
                .font(.subheadline).foregroundStyle(Paleta.textoSecundario.color)
            if ordenados.count == 2 {
                let proxima = CalculadoraDeTomas.siguienteToma(de: alternancia.pauta, despuesDe: ahora)
                Text("lista.proximaAlternancia \(Textos.momento(proxima.instante, ahora: ahora, calendario: calendario)) \(ordenados[proxima.orden].nombre)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Paleta.principal.color)
            }
        }
        .padding(.vertical, 2)
    }
}

extension Text {
    /// Datos del usuario (nombres, dosis) o textos ya traducidos: no son claves del catálogo.
    init(verbatimNombre texto: String) {
        self.init(verbatim: texto)
    }
}
