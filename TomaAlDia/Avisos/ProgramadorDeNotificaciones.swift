import Foundation
import MotorDePautas
import UserNotifications

@MainActor
protocol ProgramadorDeNotificaciones {
    func cancelarTodo() async
    /// Programa los avisos de tipo notificación y el recordatorio "Abre TomaAlDia…" (RF-28).
    func programar(_ avisos: [AvisoPlanificado], recordatorio: Date?, ahora: Date) async
}

struct NotificacionesDelSistema: ProgramadorDeNotificaciones {
    static let identificadorRecordatorio = "recordatorio-abrir"

    func cancelarTodo() async {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func programar(_ avisos: [AvisoPlanificado], recordatorio: Date?, ahora: Date) async {
        let centro = UNUserNotificationCenter.current()
        for aviso in avisos {
            let segundos = aviso.instante.timeIntervalSince(ahora)
            guard segundos >= 1 else { continue }
            let contenido = UNMutableNotificationContent()
            contenido.title = Textos.tituloAviso
            contenido.body = Textos.cuerpoAviso(aviso.medicamentos)
            contenido.sound = Sonido.notificacion
            let identificador = "toma-\(Int(aviso.instante.timeIntervalSince1970))"
            let disparador = UNTimeIntervalNotificationTrigger(timeInterval: segundos, repeats: false)
            try? await centro.add(UNNotificationRequest(identifier: identificador, content: contenido, trigger: disparador))
        }
        if let recordatorio {
            let segundos = recordatorio.timeIntervalSince(ahora)
            guard segundos >= 1 else { return }
            let contenido = UNMutableNotificationContent()
            contenido.title = Textos.tituloRecordatorio
            contenido.body = Textos.cuerpoRecordatorio
            contenido.sound = Sonido.notificacion // spec 002, RF-4
            let disparador = UNTimeIntervalNotificationTrigger(timeInterval: segundos, repeats: false)
            try? await centro.add(UNNotificationRequest(identifier: Self.identificadorRecordatorio, content: contenido, trigger: disparador))
        }
    }
}

/// Muestra las notificaciones también con la app abierta.
final class DelegadoDeNotificaciones: NSObject, UNUserNotificationCenterDelegate, Sendable {
    static let compartido = DelegadoDeNotificaciones()

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
