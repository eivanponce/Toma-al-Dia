import Foundation
import Observation
import SwiftData

/// Dependencias compartidas por las vistas.
@MainActor
@Observable
final class EntornoApp {
    let reloj: any Reloj
    let permisos: Permisos
    let replanificador: Replanificador

    /// Calendario para calcular tomas (gregoriano, spec 004 RF-4b).
    var calendario: Calendar { Calendario.deAvisos() }

    init(contexto: ModelContext, reloj: any Reloj = RelojDelSistema(),
         notificaciones: any ProgramadorDeNotificaciones = NotificacionesDelSistema(),
         alarmas: any ProgramadorDeAlarmas = AlarmasDelSistema()) {
        self.reloj = reloj
        self.permisos = Permisos()
        self.replanificador = Replanificador(contexto: contexto, notificaciones: notificaciones, alarmas: alarmas, reloj: reloj)
    }

    /// Al abrir la app o volver a primer plano (RF-24, RF-25, RF-27).
    func alActivarse() async {
        // RF-17 (spec 003): durante la animación de arranque no se piden permisos; se piden al terminar.
        if Arranque.terminado {
            await permisos.pedirSiHaceFalta()
        } else {
            await permisos.actualizar()
        }
        await replanificador.replanificar()
    }

    /// Al terminar la animación de arranque (o al saltarla).
    func arranqueTerminado() async {
        Arranque.terminado = true
        await permisos.pedirSiHaceFalta()
    }
}
