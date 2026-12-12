import SwiftUI

enum Estilo {
    /// Lado del botón "+" (con su círculo de cristal) y del logo de la cabecera (spec 003, RF-4).
    static let ladoBotonCabecera: CGFloat = 44
}

/// Cabecera de la pantalla principal: logo, nombre y "+" en una línea (spec 003, C3).
struct Cabecera: View {
    let alNuevoMedicamento: () -> Void
    let alNuevaAlternancia: () -> Void
    /// Spec 003 (C2): durante la animación de arranque el logo viene del centro y los textos aparecen al final.
    var logoVisible = true
    var textosVisibles = true
    /// Informa del marco del logo en la pantalla, para que la animación sepa adónde llevarlo.
    var alMedirLogo: (CGRect) -> Void = { _ in }

    var body: some View {
        // Alineación .center: los centros del logo, el nombre y el "+" coinciden (RF-5).
        HStack(alignment: .center, spacing: 12) {
            Image("Logo")
                .resizable()
                .interpolation(.high)
                .frame(width: Estilo.ladoBotonCabecera, height: Estilo.ladoBotonCabecera)
                .opacity(logoVisible ? 1 : 0)
                .accessibilityHidden(true)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { alMedirLogo($0) }
            Text("app.titulo")
                .font(.title2.weight(.bold))
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(Paleta.texto.color)
                .accessibilityAddTraits(.isHeader)
                .opacity(textosVisibles ? 1 : 0)
            Menu {
                Button("accion.nuevoMedicamento", systemImage: "pills", action: alNuevoMedicamento)
                Button("accion.nuevaAlternancia", systemImage: "arrow.left.arrow.right", action: alNuevaAlternancia)
            } label: {
                // Tamaño fijo: no crece con el tamaño del texto, igual que el logo (RNF-2).
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Paleta.principal.color)
                    .frame(width: Estilo.ladoBotonCabecera, height: Estilo.ladoBotonCabecera)
                    .contentShape(Circle())
            }
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel(Text("accion.anadir"))
            .opacity(textosVisibles ? 1 : 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }
}

extension View {
    /// Título de una hoja que se reduce en lugar de cortarse con "…" en idiomas largos (spec 004, RNF-2).
    func tituloDeHoja(_ titulo: LocalizedStringKey) -> some View {
        navigationTitle(titulo)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(titulo)
                        .font(.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .foregroundStyle(Paleta.texto.color)
                        .accessibilityAddTraits(.isHeader)
                }
            }
    }
}
