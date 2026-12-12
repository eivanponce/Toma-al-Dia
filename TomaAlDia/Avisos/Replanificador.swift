import BackgroundTasks
import Foundation
import MotorDePautas
import SwiftData

/// Lee los datos, calcula el plan con el motor y lo programa (cancela todo y vuelve a programar).
@MainActor
final class Replanificador {
    private let contexto: ModelContext
    private let notificaciones: any ProgramadorDeNotificaciones
    private let alarmas: any ProgramadorDeAlarmas
    private let reloj: any Reloj
    private let calendario: () -> Calendar
    private var cola: Task<Void, Never>?

    init(contexto: ModelContext,
         notificaciones: any ProgramadorDeNotificaciones,
         alarmas: any ProgramadorDeAlarmas,
         reloj: any Reloj,
         calendario: @escaping () -> Calendar = { Calendario.deAvisos() }) {
        self.contexto = contexto
        self.notificaciones = notificaciones
        self.alarmas = alarmas
        self.reloj = reloj
        self.calendario = calendario
    }

    /// Las llamadas se ejecutan de una en una para no mezclar cancelaciones y programaciones.
    func replanificar() async {
        let anterior = cola
        let tarea = Task { @MainActor in
            await anterior?.value
            await self.ejecutar()
        }
        cola = tarea
        await tarea.value
    }

    private func ejecutar() async {
        let medicamentos = (try? contexto.fetch(FetchDescriptor<Medicamento>())) ?? []
        let alternancias = (try? contexto.fetch(FetchDescriptor<Alternancia>())) ?? []
        let ahora = reloj.ahora()
        let plan = Planificador.planificar(entradas: Conversion.entradas(medicamentos: medicamentos, alternancias: alternancias),
                                           ahora: ahora, calendario: calendario(), locale: .autoupdatingCurrent)
        let avisosDeAlarma = plan.avisos.filter { $0.tipo == .alarma }
        let avisosDeNotificacion = plan.avisos.filter { $0.tipo == .notificacion }

        await alarmas.cancelarTodo()
        let programadas = await alarmas.programar(avisosDeAlarma)

        var recortados = plan.recortados
        if programadas < avisosDeAlarma.count { recortados.insert(.alarma) }
        let recordatorio = Planificador.recordatorio(avisos: avisosDeNotificacion + avisosDeAlarma.prefix(programadas),
                                                     recortados: recortados)

        await notificaciones.cancelarTodo()
        await notificaciones.programar(avisosDeNotificacion, recordatorio: recordatorio, ahora: ahora)
    }
}

/// RF-27: iOS despierta la app cuando quiere para volver a programar.
enum RefrescoEnSegundoPlano {
    static let identificador = "com.eivanponce.TomaAlDia.replanificar"

    static func solicitar(ahora: Date) {
        let peticion = BGAppRefreshTaskRequest(identifier: identificador)
        peticion.earliestBeginDate = ahora.addingTimeInterval(6 * 3600)
        try? BGTaskScheduler.shared.submit(peticion)
    }
}
