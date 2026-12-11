import Foundation
import MotorDePautas
import Testing
@testable import TomaAlDia

@Suite("Sonidos de los avisos (spec 002)")
struct SonidoTests {
    @Test("Cada tipo de aviso tiene su sonido")
    func nombrePorTipo() {
        #expect(Sonido.nombreDeArchivo(para: .notificacion) == "toma_aviso.caf")
        #expect(Sonido.nombreDeArchivo(para: .alarma) == "toma_alarma.caf")
    }

    @Test("Los dos sonidos están en la app y se pueden usar", arguments: TipoAviso.allCases)
    func estanEnLaApp(tipo: TipoAviso) throws {
        let url = try #require(Bundle.main.url(forResource: Sonido.nombreDeArchivo(para: tipo), withExtension: nil))
        #expect(Sonido.esUtilizable(url))
        #expect(Sonido.disponible(para: tipo))
    }

    @Test("Un sonido que no existe no se puede usar")
    func inexistente() {
        #expect(!Sonido.esUtilizable(URL(fileURLWithPath: "/no/existe/toma_aviso.caf")))
    }
}
