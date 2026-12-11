import Foundation
import MotorDePautas
import SwiftData
import Testing
@testable import TomaAlDia

struct RelojFijo: Reloj {
    let fecha: Date
    func ahora() -> Date { fecha }
}

@MainActor
final class NotificacionesFalsas: ProgramadorDeNotificaciones {
    var cancelaciones = 0
    var programadas: [AvisoPlanificado] = []
    var recordatorio: Date?

    func cancelarTodo() async { cancelaciones += 1; programadas = []; recordatorio = nil }
    func programar(_ avisos: [AvisoPlanificado], recordatorio: Date?, ahora: Date) async {
        programadas = avisos
        self.recordatorio = recordatorio
    }
}

@MainActor
final class AlarmasFalsas: ProgramadorDeAlarmas {
    var capacidad: Int
    var cancelaciones = 0
    var programadas: [AvisoPlanificado] = []

    init(capacidad: Int = 64) { self.capacidad = capacidad }

    func cancelarTodo() async { cancelaciones += 1; programadas = [] }
    func programar(_ avisos: [AvisoPlanificado]) async -> Int {
        programadas = Array(avisos.prefix(capacidad))
        return programadas.count
    }
}

@MainActor
@Suite("Replanificador")
struct ReplanificadorTests {
    /// Se guarda en una propiedad: si el contenedor se libera, su contexto deja de ser válido.
    let contenedor: ModelContainer

    init() throws { contenedor = try contenedorEnMemoria() }

    var calendario: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Madrid")!
        return c
    }

    @Test("Cancela todo y programa cada tipo por su lado, con el recordatorio")
    func programaElPlan() async throws {
        let contexto = contenedor.mainContext
        let notificacion = Medicamento(nombre: "Omeprazol", dosis: nil, tipoAviso: .notificacion, creado: referenciaFija)
        notificacion.asignar(.diaria(horas: [HoraDelDia(hora: 10, minuto: 0)]))
        let alarma = Medicamento(nombre: "Amoxicilina", dosis: nil, tipoAviso: .alarma, creado: referenciaFija)
        alarma.asignar(.cadaHoras(n: 8, referencia: referenciaFija))
        contexto.insert(notificacion); contexto.insert(alarma)
        try contexto.save()

        let notificaciones = NotificacionesFalsas()
        let alarmas = AlarmasFalsas()
        let cal = calendario
        let replanificador = Replanificador(contexto: contexto, notificaciones: notificaciones, alarmas: alarmas,
                                            reloj: RelojFijo(fecha: referenciaFija.addingTimeInterval(-60)), calendario: { cal })
        await replanificador.replanificar()

        #expect(notificaciones.cancelaciones == 1)
        #expect(alarmas.cancelaciones == 1)
        #expect(notificaciones.programadas.count == 7)
        #expect(notificaciones.programadas.allSatisfy { $0.tipo == .notificacion })
        #expect(alarmas.programadas.count == 21)
        #expect(alarmas.programadas.first?.instante == referenciaFija)
        let ultimo = (notificaciones.programadas + alarmas.programadas).map(\.instante).max()
        #expect(notificaciones.recordatorio == ultimo)
    }

    @Test("Si el sistema no admite más alarmas, el recordatorio va en la última alarma programada")
    func maximoDeAlarmas() async throws {
        let contexto = contenedor.mainContext
        let alarma = Medicamento(nombre: "Amoxicilina", dosis: nil, tipoAviso: .alarma, creado: referenciaFija)
        alarma.asignar(.cadaHoras(n: 8, referencia: referenciaFija))
        let notificacion = Medicamento(nombre: "Omeprazol", dosis: nil, tipoAviso: .notificacion, creado: referenciaFija)
        notificacion.asignar(.diaria(horas: [HoraDelDia(hora: 10, minuto: 0)]))
        contexto.insert(alarma); contexto.insert(notificacion)
        try contexto.save()

        let notificaciones = NotificacionesFalsas()
        let alarmas = AlarmasFalsas(capacidad: 3)
        let cal = calendario
        let replanificador = Replanificador(contexto: contexto, notificaciones: notificaciones, alarmas: alarmas,
                                            reloj: RelojFijo(fecha: referenciaFija.addingTimeInterval(-60)), calendario: { cal })
        await replanificador.replanificar()

        #expect(alarmas.programadas.count == 3)
        #expect(notificaciones.recordatorio == alarmas.programadas.last?.instante)
        #expect(notificaciones.recordatorio == referenciaFija.addingTimeInterval(16 * 3600))
    }

    @Test("Sin medicamentos no se programa nada")
    func sinMedicamentos() async throws {
        let contexto = contenedor.mainContext
        let notificaciones = NotificacionesFalsas()
        let replanificador = Replanificador(contexto: contexto, notificaciones: notificaciones, alarmas: AlarmasFalsas(),
                                            reloj: RelojFijo(fecha: referenciaFija))
        await replanificador.replanificar()
        #expect(notificaciones.programadas.isEmpty)
        #expect(notificaciones.recordatorio == nil)
    }
}
