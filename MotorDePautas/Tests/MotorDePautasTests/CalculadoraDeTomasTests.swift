import Foundation
import Testing
@testable import MotorDePautas

@Suite("Cálculo de tomas")
struct CalculadoraDeTomasTests {
    let cal = calendarioMadrid()

    // MARK: Cada N horas

    @Test("Cada 8 h cruzando la medianoche")
    func cadaOchoHorasCruzaMedianoche() {
        let pauta = Pauta.cadaHoras(n: 8, referencia: fecha("2026-01-10 16:00"))
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-01-10 16:00"), calendario: cal)
        #expect(siguiente == fecha("2026-01-11 00:00"))
    }

    @Test("Referencia en el pasado: solo tomas futuras de la misma secuencia")
    func referenciaPasada() {
        let pauta = Pauta.cadaHoras(n: 8, referencia: fecha("2026-01-10 08:00"))
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-01-10 17:30"), calendario: cal)
        #expect(siguiente == fecha("2026-01-11 00:00"))
    }

    @Test("Referencia en el futuro: la primera toma es la referencia")
    func referenciaFutura() {
        let pauta = Pauta.cadaHoras(n: 6, referencia: fecha("2026-01-10 20:00"))
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-01-10 18:00"), calendario: cal)
        #expect(siguiente == fecha("2026-01-10 20:00"))
    }

    @Test("Cada N horas son horas reales aunque cambie el horario de verano")
    func cadaHorasConCambioDeHora() {
        // 29-3-2026: a las 02:00 pasan a ser las 03:00. 00:00 CET + 8 h reales = 09:00 CEST.
        let pauta = Pauta.cadaHoras(n: 8, referencia: fecha("2026-03-29 00:00"))
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-03-29 00:00"), calendario: cal)
        #expect(siguiente == fecha("2026-03-29 09:00"))
    }

    @Test("Lista de tomas entre dos fechas")
    func listaDeTomas() {
        let pauta = Pauta.cadaHoras(n: 8, referencia: fecha("2026-01-10 08:00"))
        let tomas = CalculadoraDeTomas.tomas(de: pauta, despuesDe: fecha("2026-01-10 07:00"), hasta: fecha("2026-01-11 07:00"), calendario: cal)
        #expect(tomas == [fecha("2026-01-10 08:00"), fecha("2026-01-10 16:00"), fecha("2026-01-11 00:00")])
    }

    // MARK: Diaria

    @Test("Diaria creada a media mañana: la siguiente es hoy si no ha pasado")
    func diariaAMediaManana() {
        let pauta = Pauta.diaria(horas: [HoraDelDia(hora: 21, minuto: 0), HoraDelDia(hora: 9, minuto: 0)])
        #expect(CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-01-10 10:30"), calendario: cal) == fecha("2026-01-10 21:00"))
        #expect(CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-01-10 21:00"), calendario: cal) == fecha("2026-01-11 09:00"))
    }

    @Test("Diaria mantiene la hora local al cambiar el horario de verano")
    func diariaMantieneHoraLocal() {
        let pauta = Pauta.diaria(horas: [HoraDelDia(hora: 9, minuto: 0)])
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-03-28 10:00"), calendario: cal)
        #expect(siguiente == fecha("2026-03-29 09:00"))
    }

    @Test("Diaria a una hora que no existe ese día: primera hora válida posterior")
    func diariaHoraInexistente() {
        let pauta = Pauta.diaria(horas: [HoraDelDia(hora: 2, minuto: 30)])
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-03-29 00:00"), calendario: cal)
        // 02:30 no existe el 29-3-2026: la primera hora válida posterior son las 03:00 CEST (01:00 UTC).
        #expect(siguiente == fechaUTC("2026-03-29T01:00:00Z"))
    }

    @Test("Diaria a una hora que existe dos veces: solo la primera")
    func diariaHoraRepetida() {
        let pauta = Pauta.diaria(horas: [HoraDelDia(hora: 2, minuto: 30)])
        let tomas = CalculadoraDeTomas.tomas(de: pauta, despuesDe: fecha("2026-10-25 00:00"), hasta: fecha("2026-10-25 12:00"), calendario: cal)
        #expect(tomas == [fechaUTC("2026-10-25T00:30:00Z")])
    }

    // MARK: Cada N días, semanas o meses

    @Test("Mensual el día 31: último día de los meses cortos, y vuelve al 31")
    func mensualDia31() {
        let pauta = Pauta.cadaPeriodo(n: 1, unidad: .meses, referencia: fecha("2026-01-31 09:00"))
        let tomas = CalculadoraDeTomas.tomas(de: pauta, despuesDe: fecha("2026-01-31 09:00"), hasta: fecha("2026-05-31 10:00"), calendario: cal)
        #expect(tomas == [fecha("2026-02-28 09:00"), fecha("2026-03-31 09:00"), fecha("2026-04-30 09:00"), fecha("2026-05-31 09:00")])
    }

    @Test("Semanal: mismo día de la semana que la referencia")
    func semanal() {
        let pauta = Pauta.cadaPeriodo(n: 1, unidad: .semanas, referencia: fecha("2026-01-05 09:00"))
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-01-07 12:00"), calendario: cal)
        #expect(siguiente == fecha("2026-01-12 09:00"))
    }

    @Test("Cada 2 días mantiene la hora local con cambio de horario")
    func cadaDosDiasConCambioDeHora() {
        let pauta = Pauta.cadaPeriodo(n: 2, unidad: .dias, referencia: fecha("2026-03-28 09:00"))
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-03-28 09:00"), calendario: cal)
        #expect(siguiente == fecha("2026-03-30 09:00"))
    }

    @Test("Periodo con referencia muy antigua sigue funcionando")
    func periodoReferenciaAntigua() {
        let pauta = Pauta.cadaPeriodo(n: 1, unidad: .dias, referencia: fecha("2024-01-01 08:00"))
        let siguiente = CalculadoraDeTomas.siguienteToma(de: pauta, despuesDe: fecha("2026-06-15 10:00"), calendario: cal)
        #expect(siguiente == fecha("2026-06-16 08:00"))
    }

    // MARK: Alternancia

    @Test("Alternancia cada 4 h: ibuprofeno, paracetamol, ibuprofeno…")
    func alternanciaOrden() {
        let alternancia = PautaAlternancia(intervaloHoras: 4, referencia: fecha("2026-01-10 08:00"), ordenQueEmpieza: 0)
        let tomas = CalculadoraDeTomas.tomas(de: alternancia, despuesDe: fecha("2026-01-10 07:00"), hasta: fecha("2026-01-10 20:00"))
        #expect(tomas == [
            TomaDeAlternancia(instante: fecha("2026-01-10 08:00"), orden: 0),
            TomaDeAlternancia(instante: fecha("2026-01-10 12:00"), orden: 1),
            TomaDeAlternancia(instante: fecha("2026-01-10 16:00"), orden: 0),
            TomaDeAlternancia(instante: fecha("2026-01-10 20:00"), orden: 1),
        ])
    }

    @Test("Alternancia con referencia pasada y empezando por el segundo")
    func alternanciaReferenciaPasada() {
        let alternancia = PautaAlternancia(intervaloHoras: 4, referencia: fecha("2026-01-10 08:00"), ordenQueEmpieza: 1)
        let siguiente = CalculadoraDeTomas.siguienteToma(de: alternancia, despuesDe: fecha("2026-01-10 13:00"))
        #expect(siguiente == TomaDeAlternancia(instante: fecha("2026-01-10 16:00"), orden: 1))
    }
}
