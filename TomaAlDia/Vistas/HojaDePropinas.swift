import SwiftUI

/// Spec 005 (RF-3 a RF-9): hoja de apoyo con los importes y los mensajes de cada estado.
struct HojaDePropinas: View {
    @Bindable var modelo: ModeloPropinas
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(modelo.haInvitado ? "propinas.introGracias" : "propinas.intro \(nombreDeLaApp)")
                        .foregroundStyle(Paleta.texto.color)
                }
                .listRowBackground(Paleta.tarjeta.color)
                contenido
            }
            .scrollContentBackground(.hidden)
            .background(Paleta.fondo.color)
            .navigationTitle("propinas.titulo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("accion.cerrar") { cerrar() } }
            }
            .tint(Paleta.principal.color)
        }
        .presentationDetents([.medium, .large])
        .task { if case .gracias = modelo.estado {} else { await modelo.abrirHoja() } }
    }

    /// Nombre de la app en el idioma del iPhone (spec 004).
    private var nombreDeLaApp: String { String(localized: "app.titulo") }

    @ViewBuilder
    private var contenido: some View {
        switch modelo.estado {
        case .cargando:
            Section { HStack { Spacer(); ProgressView(); Spacer() } }
                .listRowBackground(Paleta.tarjeta.color)
        case .disponibles(let ofertas):
            filas(ofertas, activas: true)
        case .comprando(let ofertas):
            filas(ofertas, activas: false)
        case .fallo(let ofertas):
            mensaje("propinas.fallo", systemImage: "exclamationmark.circle")
            filas(ofertas, activas: true)
        case .pendiente:
            mensaje("propinas.pendiente", systemImage: "hourglass")
        case .gracias:
            Section {
                Text("propinas.gracias")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Paleta.texto.color)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .listRowBackground(Paleta.tarjeta.color)
        case .noDisponible:
            mensaje("propinas.noDisponible", systemImage: "wifi.slash")
            Section {
                Button("propinas.reintentar") { Task { await modelo.abrirHoja() } }
            }
            .listRowBackground(Paleta.tarjeta.color)
        }
    }

    private func filas(_ ofertas: [OfertaPropina], activas: Bool) -> some View {
        Section {
            ForEach(ofertas) { oferta in
                Button { Task { await modelo.invitar(oferta) } } label: {
                    HStack(spacing: 12) {
                        Text(verbatimNombre: oferta.importe.emoji).accessibilityHidden(true)
                        Text(verbatimNombre: oferta.importe.nombre).foregroundStyle(Paleta.texto.color)
                        Spacer()
                        Text(verbatimNombre: oferta.precio)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Paleta.principal.color)
                    }
                    // RNF-6: VoiceOver lee "Café, 0,99 €", sin el emoji.
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatimNombre: "\(oferta.importe.nombre), \(oferta.precio)"))
                    .accessibilityAddTraits(.isButton)
                }
                .disabled(!activas)
            }
        }
        .listRowBackground(Paleta.tarjeta.color)
    }

    private func mensaje(_ clave: LocalizedStringKey, systemImage icono: String) -> some View {
        Section {
            Label(clave, systemImage: icono).foregroundStyle(Paleta.texto.color)
        }
        .listRowBackground(Paleta.tarjeta.color)
    }
}
