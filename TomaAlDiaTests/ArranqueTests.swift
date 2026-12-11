import Testing
import UIKit
@testable import TomaAlDia

@MainActor
@Suite("Arranque (spec 003, C2)")
struct ArranqueTests {
    @Test("La animación completa dura como mucho 1 segundo y el fundido final, 0,3 s (RF-13)")
    func duracionCompleta() {
        #expect(Arranque.duracionTotal <= 1)
        #expect(Arranque.espera + Arranque.desplazamiento + Arranque.fundidoContenido == Arranque.duracionTotal)
        #expect(Arranque.fundidoContenido <= 0.3)
    }

    @Test("Con «Reducir movimiento», el fundido dura como mucho 0,5 segundos (RF-15)")
    func fundidoReducido() {
        #expect(Arranque.fundidoReducido <= 0.5)
    }

    @Test("El color de la pantalla de arranque coincide con el fondo de la paleta (RF-12)")
    func fondoDeArranque() throws {
        let fondo = try #require(UIColor(named: "Fondo"))
        for (estilo, esperado) in [(UIUserInterfaceStyle.light, Paleta.fondo.claro), (.dark, Paleta.fondo.oscuro)] {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            fondo.resolvedColor(with: UITraitCollection(userInterfaceStyle: estilo)).getRed(&r, green: &g, blue: &b, alpha: &a)
            #expect(abs(Double(r) - esperado.rojo) < 0.005 && abs(Double(g) - esperado.verde) < 0.005 && abs(Double(b) - esperado.azul) < 0.005,
                    "Fondo.colorset no coincide con Paleta.fondo en \(estilo == .dark ? "oscuro" : "claro")")
        }
    }

    @Test("El logo de la pantalla de arranque existe")
    func logoDeArranque() {
        #expect(UIImage(named: "LogoArranque") != nil)
    }
}
