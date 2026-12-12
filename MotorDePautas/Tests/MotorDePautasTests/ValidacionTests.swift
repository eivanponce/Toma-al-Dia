import Foundation
import Testing
@testable import MotorDePautas

@Suite("Validación")
struct ValidacionTests {
    let cal = calendarioMadrid()
    let ahora = fecha("2026-01-10 12:00")

    @Test("Nombre vacío o solo con espacios")
    func nombreVacio() {
        #expect(Validacion.validarDatos(nombre: "", dosis: nil, otrosNombres: []) == [.nombreVacio])
        #expect(Validacion.validarDatos(nombre: "   ", dosis: nil, otrosNombres: []) == [.nombreVacio])
    }

    @Test("Nombre de 40 caracteres vale; de 41, no; los espacios de los extremos no cuentan")
    func nombreLargo() {
        #expect(Validacion.validarDatos(nombre: "  " + String(repeating: "a", count: 40) + " ", dosis: nil, otrosNombres: []).isEmpty)
        #expect(Validacion.validarDatos(nombre: String(repeating: "a", count: 41), dosis: nil, otrosNombres: []) == [.nombreDemasiadoLargo])
    }

    @Test("Nombre repetido sin distinguir mayúsculas ni tildes")
    func nombreRepetido() {
        #expect(Validacion.validarDatos(nombre: "Paracetamol ", dosis: nil, otrosNombres: ["PARACETAMOL"]) == [.nombreRepetido])
        #expect(Validacion.validarDatos(nombre: "Antibiotico", dosis: nil, otrosNombres: ["antibiótico"]) == [.nombreRepetido])
        #expect(Validacion.validarDatos(nombre: "Ibuprofeno", dosis: nil, otrosNombres: ["Paracetamol"]).isEmpty)
    }

    @Test("Dosis de más de 30 caracteres")
    func dosisLarga() {
        #expect(Validacion.validarDatos(nombre: "A", dosis: String(repeating: "x", count: 30), otrosNombres: []).isEmpty)
        #expect(Validacion.validarDatos(nombre: "A", dosis: String(repeating: "x", count: 31), otrosNombres: []) == [.dosisDemasiadoLarga])
    }

    @Test("Pauta diaria: de 1 a 12 horas distintas")
    func pautaDiaria() {
        #expect(Validacion.validarPauta(.diaria(horas: []), ahora: ahora, calendario: cal) == [.sinHoras])
        let trece = (0..<13).map { HoraDelDia(hora: $0, minuto: 0) }
        #expect(Validacion.validarPauta(.diaria(horas: trece), ahora: ahora, calendario: cal) == [.demasiadasHoras])
        let repetidas = [HoraDelDia(hora: 9, minuto: 0), HoraDelDia(hora: 9, minuto: 0)]
        #expect(Validacion.validarPauta(.diaria(horas: repetidas), ahora: ahora, calendario: cal) == [.horasRepetidas])
        #expect(Validacion.validarPauta(.diaria(horas: [HoraDelDia(hora: 9, minuto: 0)]), ahora: ahora, calendario: cal).isEmpty)
    }

    @Test("Cada N horas: N de 1 a 24")
    func rangoCadaHoras() {
        #expect(Validacion.validarPauta(.cadaHoras(n: 0, referencia: ahora), ahora: ahora, calendario: cal) == [.intervaloFueraDeRango])
        #expect(Validacion.validarPauta(.cadaHoras(n: 25, referencia: ahora), ahora: ahora, calendario: cal) == [.intervaloFueraDeRango])
        #expect(Validacion.validarPauta(.cadaHoras(n: 24, referencia: ahora), ahora: ahora, calendario: cal).isEmpty)
    }

    @Test("Cada N días, semanas o meses: N de 1 a 30")
    func rangoPeriodo() {
        #expect(Validacion.validarPauta(.cadaPeriodo(n: 31, unidad: .dias, referencia: ahora), ahora: ahora, calendario: cal) == [.intervaloFueraDeRango])
        #expect(Validacion.validarPauta(.cadaPeriodo(n: 30, unidad: .dias, referencia: ahora), ahora: ahora, calendario: cal).isEmpty)
    }

    @Test("La referencia debe estar como mucho un intervalo antes o después de ahora")
    func rangoDeReferencia() {
        let bien = Pauta.cadaHoras(n: 8, referencia: fecha("2026-01-10 04:00"))
        #expect(Validacion.validarPauta(bien, ahora: ahora, calendario: cal).isEmpty)
        let mal = Pauta.cadaHoras(n: 8, referencia: fecha("2026-01-10 03:59"))
        #expect(Validacion.validarPauta(mal, ahora: ahora, calendario: cal)
                == [.referenciaFueraDeRango(desde: fecha("2026-01-10 04:00"), hasta: fecha("2026-01-10 20:00"))])
        let mensual = Pauta.cadaPeriodo(n: 1, unidad: .meses, referencia: fecha("2026-02-10 12:00"))
        #expect(Validacion.validarPauta(mensual, ahora: ahora, calendario: cal).isEmpty)
        let mensualMal = Pauta.cadaPeriodo(n: 1, unidad: .meses, referencia: fecha("2026-02-10 12:01"))
        #expect(!Validacion.validarPauta(mensualMal, ahora: ahora, calendario: cal).isEmpty)
    }

    @Test("Alternancia: H de 1 a 12, referencia en ±2·H y nombres distintos")
    func alternancia() {
        let bien = PautaAlternancia(intervaloHoras: 4, referencia: fecha("2026-01-10 04:00"), ordenQueEmpieza: 0)
        #expect(Validacion.validarAlternancia(bien, nombres: ["Ibuprofeno", "Paracetamol"], ahora: ahora).isEmpty)
        let fueraDeRango = PautaAlternancia(intervaloHoras: 13, referencia: ahora, ordenQueEmpieza: 0)
        #expect(Validacion.validarAlternancia(fueraDeRango, nombres: ["A", "B"], ahora: ahora) == [.intervaloFueraDeRango])
        let referenciaMal = PautaAlternancia(intervaloHoras: 4, referencia: fecha("2026-01-10 03:59"), ordenQueEmpieza: 0)
        #expect(Validacion.validarAlternancia(referenciaMal, nombres: ["A", "B"], ahora: ahora)
                == [.referenciaFueraDeRango(desde: fecha("2026-01-10 04:00"), hasta: fecha("2026-01-10 20:00"))])
        #expect(Validacion.validarAlternancia(bien, nombres: ["Ibuprofeno", "ibuprofeno "], ahora: ahora) == [.nombresIgualesEnAlternancia])
    }
}

@Suite("Validación según el idioma (spec 004, RF-6c)")
struct ValidacionIdiomaTests {
    @Test("En turco, «ILAÇ» y «ılaç» son el mismo nombre; en español, no")
    func turco() {
        let turco = Locale(identifier: "tr_TR")
        #expect(Validacion.validarDatos(nombre: "ılaç", dosis: nil, otrosNombres: ["ILAÇ"], locale: turco) == [.nombreRepetido])
        #expect(Validacion.validarDatos(nombre: "ılaç", dosis: nil, otrosNombres: ["ILAÇ"], locale: Locale(identifier: "es_ES")).isEmpty)
    }

    @Test("Los nombres de un aviso agrupado se ordenan según el idioma")
    func ordenSegunIdioma() {
        let z = medicamento("Zink"), o = medicamento("Örtte")
        let diaria = Pauta.diaria(horas: [HoraDelDia(hora: 8, minuto: 0)])
        let ahora = fecha("2026-01-10 07:30")
        func nombres(_ locale: Locale) -> [String] {
            Planificador.planificar(entradas: [.medicamento(z, diaria), .medicamento(o, diaria)], ahora: ahora,
                                    calendario: calendarioMadrid(), horizonte: 3600, locale: locale)
                .avisos.first?.medicamentos.map(\.nombre) ?? []
        }
        #expect(nombres(Locale(identifier: "sv_SE")) == ["Zink", "Örtte"]) // en sueco, Ö va después de Z
        #expect(nombres(Locale(identifier: "es_ES")) == ["Örtte", "Zink"])
    }
}
