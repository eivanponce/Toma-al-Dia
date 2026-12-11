import Foundation
import Testing
@testable import MotorDePautas

@Suite("Reprogramación")
struct ReprogramacionTests {
    let cal = calendarioMadrid()

    @Test("La referencia propuesta es la próxima toma")
    func referenciaPropuesta() {
        let pauta = Pauta.cadaHoras(n: 8, referencia: fecha("2026-01-01 08:00"))
        #expect(Reprogramacion.referenciaPropuesta(de: pauta, ahora: fecha("2026-01-10 17:30"), calendario: cal) == fecha("2026-01-11 00:00"))
        #expect(Reprogramacion.referenciaPropuesta(de: .diaria(horas: [HoraDelDia(hora: 9, minuto: 0)]), ahora: fecha("2026-01-10 17:30"), calendario: cal) == nil)
    }

    @Test("En la alternancia propone también el medicamento al que le toca")
    func referenciaPropuestaAlternancia() {
        let alternancia = PautaAlternancia(intervaloHoras: 4, referencia: fecha("2026-01-10 08:00"), ordenQueEmpieza: 0)
        let propuesta = Reprogramacion.referenciaPropuesta(de: alternancia, ahora: fecha("2026-01-10 13:00"))
        #expect(propuesta == TomaDeAlternancia(instante: fecha("2026-01-10 16:00"), orden: 0))
    }

    @Test("Reprogramar cambia la referencia y quita los segundos")
    func reprogramarPauta() {
        let pauta = Pauta.cadaHoras(n: 8, referencia: fecha("2026-01-10 08:00"))
        let conSegundos = fecha("2026-01-10 17:30").addingTimeInterval(45)
        #expect(Reprogramacion.reprogramar(pauta, nuevaReferencia: conSegundos, calendario: cal)
                == .cadaHoras(n: 8, referencia: fecha("2026-01-10 17:30")))
        let mensual = Pauta.cadaPeriodo(n: 1, unidad: .meses, referencia: fecha("2026-01-05 09:00"))
        #expect(Reprogramacion.reprogramar(mensual, nuevaReferencia: fecha("2026-01-07 10:00"), calendario: cal)
                == .cadaPeriodo(n: 1, unidad: .meses, referencia: fecha("2026-01-07 10:00")))
    }

    @Test("Reprogramar una alternancia fija la hora y el medicamento que toma en ella")
    func reprogramarAlternancia() {
        let alternancia = PautaAlternancia(intervaloHoras: 4, referencia: fecha("2026-01-10 08:00"), ordenQueEmpieza: 0)
        let nueva = Reprogramacion.reprogramar(alternancia, nuevaReferencia: fecha("2026-01-10 21:00"), ordenQueToma: 0, calendario: cal)
        #expect(nueva == PautaAlternancia(intervaloHoras: 4, referencia: fecha("2026-01-10 21:00"), ordenQueEmpieza: 0))
        let tomas = CalculadoraDeTomas.tomas(de: nueva, despuesDe: fecha("2026-01-10 20:00"), hasta: fecha("2026-01-11 01:00"))
        #expect(tomas.map(\.orden) == [0, 1])
    }
}
