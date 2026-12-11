import SwiftUI
import UIKit

/// Color RGB con componentes de 0 a 1 (sRGB).
struct ColorRGB: Equatable, Sendable {
    let rojo: Double, verde: Double, azul: Double

    init(hex: UInt32) {
        rojo = Double((hex >> 16) & 0xFF) / 255
        verde = Double((hex >> 8) & 0xFF) / 255
        azul = Double(hex & 0xFF) / 255
    }

    var uiColor: UIColor { UIColor(red: rojo, green: verde, blue: azul, alpha: 1) }
}

/// Un color con su valor en modo claro y en modo oscuro.
struct ParDeColores: Sendable {
    let claro: ColorRGB
    let oscuro: ColorRGB

    /// Color que cambia solo con el modo claro u oscuro del sistema.
    var color: Color {
        let claro = claro.uiColor, oscuro = oscuro.uiColor
        return Color(UIColor { $0.userInterfaceStyle == .dark ? oscuro : claro })
    }
}

/// Spec 003 (C4): colores del logo, ajustados para cumplir el contraste WCAG AA (RNF-1).
/// Es la única fuente de colores de la app; EstiloTests comprueba el contraste de cada pareja.
enum Paleta {
    /// Menta muy suave en claro; negro con un ligero tono verde en oscuro (RF-10).
    static let fondo = ParDeColores(claro: ColorRGB(hex: 0xF1F8F6), oscuro: ColorRGB(hex: 0x0A1311))
    static let tarjeta = ParDeColores(claro: ColorRGB(hex: 0xFFFFFF), oscuro: ColorRGB(hex: 0x14201D))
    static let texto = ParDeColores(claro: ColorRGB(hex: 0x10201D), oscuro: ColorRGB(hex: 0xE8F2EF))
    static let textoSecundario = ParDeColores(claro: ColorRGB(hex: 0x4A5E59), oscuro: ColorRGB(hex: 0xA3B8B3))
    /// Verde azulado del logo (#0F766E); en oscuro, un tono más claro para que se lea (RF-8).
    static let principal = ParDeColores(claro: ColorRGB(hex: 0x0F766E), oscuro: ColorRGB(hex: 0x2DD4BF))
    /// Texto sobre los botones de color principal.
    static let sobrePrincipal = ParDeColores(claro: ColorRGB(hex: 0xFFFFFF), oscuro: ColorRGB(hex: 0x04201C))
    /// Fondo de la acción "Reprogramar" al deslizar: el verde oscuro en los dos modos, porque iOS
    /// pinta su texto en blanco (contraste ≥ 4,5:1, comprobado en EstiloTests).
    static let accionDeslizar = Color(principal.claro.uiColor)
    /// Naranja del logo (#F97316), más oscuro en claro y más claro en oscuro por contraste (RF-9).
    static let alarma = ParDeColores(claro: ColorRGB(hex: 0xC2410C), oscuro: ColorRGB(hex: 0xFB923C))
}
