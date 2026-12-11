import SwiftUI

/// Spec 003 (C2): animación del logo desde el centro de la pantalla de arranque hasta la cabecera.
@MainActor
enum Arranque {
    /// Pausa con el logo en el centro, para que se vea tras el zoom de apertura de iOS.
    static let espera: Double = 0.25
    /// Desplazamiento del logo hasta la cabecera.
    static let desplazamiento: Double = 0.5
    /// Fundido del nombre y del contenido al final (RF-13: dentro de los últimos 0,3 s; total ≤ 1 s).
    static let fundidoContenido: Double = 0.25
    /// Con «Reducir movimiento»: solo un fundido (RF-15: ≤ 0,5 s).
    static let fundidoReducido: Double = 0.4
    /// Lado del logo en la pantalla de arranque: el mismo que `LogoArranque` (160 pt).
    static let ladoLogo: CGFloat = 160

    static var duracionTotal: Double { espera + desplazamiento + fundidoContenido }

    /// Arranque en frío = primera vez que se ve la pantalla principal desde que iOS cargó la app.
    static var yaMostrado = false
    /// La animación ha terminado (o no hacía falta): ya se pueden pedir los permisos (RF-17).
    static var terminado = false
}

/// Capa superpuesta durante la animación: un único logo que va del centro (igual que la pantalla de
/// arranque de iOS) al hueco del logo de la cabecera, y una superficie que ignora los toques (RF-16).
struct CapaDeArranque: View {
    /// Marco del logo de la cabecera, en coordenadas de la pantalla.
    let destino: CGRect
    let enCabecera: Bool
    let opacidadLogo: Double

    var body: some View {
        GeometryReader { pantalla in
            let tamano = pantalla.size
            let centro = CGPoint(x: tamano.width / 2, y: tamano.height / 2)
            let lado = enCabecera && destino != .zero ? destino.width : Arranque.ladoLogo
            let posicion = enCabecera && destino != .zero ? CGPoint(x: destino.midX, y: destino.midY) : centro
            ZStack {
                Color.clear.contentShape(Rectangle())
                Image("LogoArranque")
                    .resizable()
                    .frame(width: lado, height: lado)
                    .position(posicion)
                    .opacity(opacidadLogo)
                    .accessibilityHidden(true)
            }
        }
        .ignoresSafeArea()
    }
}
