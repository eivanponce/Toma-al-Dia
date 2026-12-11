import Foundation

/// Relación de contraste de WCAG 2.x entre dos colores (de 1 a 21).
enum Contraste {
    static func luminancia(_ color: ColorRGB) -> Double {
        func lineal(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        return 0.2126 * lineal(color.rojo) + 0.7152 * lineal(color.verde) + 0.0722 * lineal(color.azul)
    }

    static func relacion(_ a: ColorRGB, _ b: ColorRGB) -> Double {
        let (la, lb) = (luminancia(a), luminancia(b))
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }
}
