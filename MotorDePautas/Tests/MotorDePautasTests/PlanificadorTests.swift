import Foundation
import Testing
@testable import MotorDePautas

@Suite("Planificador de avisos")
struct PlanificadorTests {
    let cal = calendarioMadrid()
    let ahora = fecha("2026-01-10 07:30")

    @Test("Tomas del mismo minuto y tipo van en un solo aviso; de distinto tipo, por separado")
    func agrupacion() {
        let ibu = medicamento("Ibuprofeno", .notificacion)
        let anti = medicamento("Antibiótico", .notificacion)
        let otro = medicamento("Omeprazol", .alarma)
        let diaria = Pauta.diaria(horas: [HoraDelDia(hora: 8, minuto: 0)])
        let plan = Planificador.planificar(
            entradas: [.medicamento(ibu, diaria), .medicamento(anti, diaria), .medicamento(otro, diaria)],
            ahora: ahora, calendario: cal, horizonte: 3600)
        #expect(plan.avisos == [
            AvisoPlanificado(instante: fecha("2026-01-10 08:00"), tipo: .notificacion, medicamentos: [anti, ibu]),
            AvisoPlanificado(instante: fecha("2026-01-10 08:00"), tipo: .alarma, medicamentos: [otro]),
        ])
    }

    @Test("Horizonte de 7 días y recordatorio en el último aviso si no se recorta nada")
    func horizonteYRecordatorio() {
        let ibu = medicamento("Ibuprofeno")
        let plan = Planificador.planificar(
            entradas: [.medicamento(ibu, .diaria(horas: [HoraDelDia(hora: 9, minuto: 0)]))],
            ahora: ahora, calendario: cal)
        #expect(plan.avisos.count == 7)
        #expect(plan.avisos.last?.instante == fecha("2026-01-16 09:00"))
        #expect(plan.recortados.isEmpty)
        #expect(plan.recordatorio == fecha("2026-01-16 09:00"))
    }

    @Test("Se recorta al máximo de notificaciones y el recordatorio va en el último de ese tipo")
    func recorte() {
        let cadaHora = medicamento("Cada hora", .notificacion)
        let alarma = medicamento("Alarma", .alarma)
        let plan = Planificador.planificar(
            entradas: [
                .medicamento(cadaHora, .cadaHoras(n: 1, referencia: fecha("2026-01-10 08:00"))),
                .medicamento(alarma, .diaria(horas: [HoraDelDia(hora: 9, minuto: 0)])),
            ],
            ahora: ahora, calendario: cal)
        let notificaciones = plan.avisos.filter { $0.tipo == .notificacion }
        #expect(notificaciones.count == 63)
        #expect(plan.recortados == [.notificacion])
        #expect(plan.recordatorio == notificaciones.last?.instante)
        #expect(plan.recordatorio == fecha("2026-01-12 22:00"))
        #expect(plan.avisos.filter { $0.tipo == .alarma }.count == 7)
    }

    @Test("Alternancia: cada toma avisa con el tipo del medicamento al que le toca")
    func alternanciaTipos() {
        let ibu = medicamento("Ibuprofeno", .alarma)
        let para = medicamento("Paracetamol", .notificacion)
        let alternancia = PautaAlternancia(intervaloHoras: 4, referencia: fecha("2026-01-10 08:00"), ordenQueEmpieza: 0)
        let plan = Planificador.planificar(entradas: [.alternancia([ibu, para], alternancia)],
                                           ahora: ahora, calendario: cal, horizonte: 9 * 3600)
        #expect(plan.avisos == [
            AvisoPlanificado(instante: fecha("2026-01-10 08:00"), tipo: .alarma, medicamentos: [ibu]),
            AvisoPlanificado(instante: fecha("2026-01-10 12:00"), tipo: .notificacion, medicamentos: [para]),
            AvisoPlanificado(instante: fecha("2026-01-10 16:00"), tipo: .alarma, medicamentos: [ibu]),
        ])
    }

    @Test("Sin medicamentos no hay avisos ni recordatorio")
    func vacio() {
        let plan = Planificador.planificar(entradas: [], ahora: ahora, calendario: cal)
        #expect(plan.avisos.isEmpty)
        #expect(plan.recordatorio == nil)
    }

    @Test("Recordatorio cuando las alarmas se agotan antes de lo previsto")
    func recordatorioConAlarmasAgotadas() {
        let avisos = [
            AvisoPlanificado(instante: fecha("2026-01-10 08:00"), tipo: .alarma, medicamentos: []),
            AvisoPlanificado(instante: fecha("2026-01-11 08:00"), tipo: .notificacion, medicamentos: []),
        ]
        #expect(Planificador.recordatorio(avisos: avisos, recortados: [.alarma]) == fecha("2026-01-10 08:00"))
        #expect(Planificador.recordatorio(avisos: avisos, recortados: []) == fecha("2026-01-11 08:00"))
    }
}
