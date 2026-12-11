import AlarmKit
import Foundation
import MotorDePautas
import SwiftUI

@MainActor
protocol ProgramadorDeAlarmas {
    func cancelarTodo() async
    /// Programa en orden y devuelve cuántas alarmas se han podido programar
    /// (menos que `avisos.count` si el sistema llega a su máximo).
    func programar(_ avisos: [AvisoPlanificado]) async -> Int
}

/// AlarmKit necesita un tipo de metadatos, aunque no guardemos nada en él.
struct MetadatosDeToma: AlarmMetadata {}

struct AlarmasDelSistema: ProgramadorDeAlarmas {
    func cancelarTodo() async {
        let gestor = AlarmManager.shared
        // No se corta una alarma que esté sonando en este momento.
        for alarma in (try? gestor.alarms) ?? [] where alarma.state != .alerting {
            try? gestor.cancel(id: alarma.id)
        }
    }

    func programar(_ avisos: [AvisoPlanificado]) async -> Int {
        guard AlarmManager.shared.authorizationState == .authorized else { return 0 }
        var programadas = 0
        for aviso in avisos {
            let configuracion = AlarmManager.AlarmConfiguration<MetadatosDeToma>.alarm(
                schedule: .fixed(aviso.instante),
                attributes: AlarmAttributes(presentation: AlarmPresentation(alert: alerta(para: aviso)),
                                            metadata: MetadatosDeToma(),
                                            tintColor: .teal),
                sound: Sonido.alarma)
            do {
                _ = try await AlarmManager.shared.schedule(id: UUID(), configuration: configuracion)
                programadas += 1
            } catch AlarmManager.AlarmError.maximumLimitReached {
                break
            } catch {
                continue
            }
        }
        return programadas
    }

    /// RF-21: solo "Detener", sin posponer ni otros botones.
    private func alerta(para aviso: AvisoPlanificado) -> AlarmPresentation.Alert {
        let titulo = Textos.tituloAlarma(aviso.medicamentos)
        if #available(iOS 26.1, *) {
            return AlarmPresentation.Alert(title: titulo)
        } else {
            return AlarmPresentation.Alert(title: titulo,
                                           stopButton: AlarmButton(text: "alarma.detener", textColor: .white, systemImageName: "stop.circle"))
        }
    }
}
