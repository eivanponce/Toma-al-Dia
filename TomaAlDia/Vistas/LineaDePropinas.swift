import SwiftUI

/// Spec 005 (RF-1, RF-2): línea fija abajo para invitar al autor a un café.
struct LineaDePropinas: View {
    let haInvitado: Bool
    let alTocar: () -> Void

    var body: some View {
        Button(action: alTocar) {
            Text(haInvitado ? "propinas.linea.gracias" : "propinas.linea.invitar")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Paleta.principal.color)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .background(alignment: .top) {
            Rectangle().fill(Paleta.textoSecundario.color.opacity(0.25)).frame(height: 0.5)
        }
    }
}
