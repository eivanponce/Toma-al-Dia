import Testing
@testable import TomaAlDia

@Suite("Estética: contraste de la paleta (spec 003, RNF-1)")
struct EstiloTests {
    enum Modo: String, CaseIterable { case claro, oscuro }

    func valor(_ par: ParDeColores, _ modo: Modo) -> ColorRGB { modo == .claro ? par.claro : par.oscuro }

    @Test("La fórmula de contraste da los valores de referencia de WCAG")
    func formula() {
        #expect(abs(Contraste.relacion(ColorRGB(hex: 0x000000), ColorRGB(hex: 0xFFFFFF)) - 21) < 0.01)
        #expect(abs(Contraste.relacion(ColorRGB(hex: 0x777777), ColorRGB(hex: 0xFFFFFF)) - 4.48) < 0.01)
        #expect(Contraste.relacion(ColorRGB(hex: 0x123456), ColorRGB(hex: 0x123456)) == 1)
    }

    @Test("Los textos tienen al menos 4,5:1 sobre el fondo y las tarjetas", arguments: Modo.allCases)
    func textos(modo: Modo) {
        let parejas: [(String, ParDeColores, ParDeColores)] = [
            ("texto/fondo", Paleta.texto, Paleta.fondo), ("texto/tarjeta", Paleta.texto, Paleta.tarjeta),
            ("textoSecundario/fondo", Paleta.textoSecundario, Paleta.fondo),
            ("textoSecundario/tarjeta", Paleta.textoSecundario, Paleta.tarjeta),
            ("principal/fondo", Paleta.principal, Paleta.fondo), ("principal/tarjeta", Paleta.principal, Paleta.tarjeta),
            ("alarma/tarjeta", Paleta.alarma, Paleta.tarjeta), // "Faltan permisos" es texto naranja
            ("sobrePrincipal/principal", Paleta.sobrePrincipal, Paleta.principal),
        ]
        for (nombre, delante, detras) in parejas {
            let relacion = Contraste.relacion(valor(delante, modo), valor(detras, modo))
            #expect(relacion >= 4.5, "\(nombre) en modo \(modo.rawValue): \(relacion)")
        }
    }

    @Test("Los iconos tienen al menos 3:1 sobre las tarjetas", arguments: Modo.allCases)
    func iconos(modo: Modo) {
        for (nombre, icono) in [("principal", Paleta.principal), ("alarma", Paleta.alarma)] {
            let relacion = Contraste.relacion(valor(icono, modo), valor(Paleta.tarjeta, modo))
            #expect(relacion >= 3, "icono \(nombre) en modo \(modo.rawValue): \(relacion)")
        }
    }

    @Test("El texto blanco de la acción de deslizar se lee sobre el verde oscuro")
    func accionDeslizar() {
        #expect(Contraste.relacion(ColorRGB(hex: 0xFFFFFF), Paleta.principal.claro) >= 4.5)
    }

    @Test("Las tarjetas se distinguen del fondo en los dos modos (RF-10)", arguments: Modo.allCases)
    func tarjetas(modo: Modo) {
        #expect(valor(Paleta.tarjeta, modo) != valor(Paleta.fondo, modo))
    }
}
