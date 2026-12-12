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
    /// Spec 005: apoyo con propinas.
    let propinas: ModeloPropinas

    /// Calendario para calcular tomas (gregoriano, spec 004 RF-4b).
    var calendario: Calendar { Calendario.deAvisos() }

    init(contexto: ModelContext, reloj: any Reloj = RelojDelSistema(),
         notificaciones: any ProgramadorDeNotificaciones = NotificacionesDelSistema(),
         alarmas: any ProgramadorDeAlarmas = AlarmasDelSistema()) {
        self.reloj = reloj
        self.permisos = Permisos()
        self.replanificador = Replanificador(contexto: contexto, notificaciones: notificaciones, alarmas: alarmas, reloj: reloj)
        #if DEBUG
        // Spec 006: la captura de propinas usa una tienda de ejemplo (StoreKit no usa el .storekit desde la terminal).
        self.propinas = ModeloPropinas(tienda: ModoCaptura.propinas ? TiendaDeEjemplo() : TiendaStoreKit())
        #else
        self.propinas = ModeloPropinas(tienda: TiendaStoreKit())
        #endif
        // RF-7 y RF-10: recoger propinas aprobadas más tarde o sin terminar desde el arranque.
        self.propinas.empezarAEscuchar()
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
        #if DEBUG
        if ModoCaptura.tienda { return }
        #endif
        await permisos.pedirSiHaceFalta()
    }
}
