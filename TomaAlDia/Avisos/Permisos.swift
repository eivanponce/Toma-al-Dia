import AlarmKit
import Foundation
import Observation
import UserNotifications

/// RF-24 y RF-25: pide los dos permisos al primer arranque y expone su estado.
@MainActor
@Observable
final class Permisos {
    private(set) var notificacionesConcedidas = true
    private(set) var alarmasConcedidas = true

    func pedirSiHaceFalta() async {
        let centro = UNUserNotificationCenter.current()
        if await centro.notificationSettings().authorizationStatus == .notDetermined {
            _ = try? await centro.requestAuthorization(options: [.alert, .sound])
        }
        if AlarmManager.shared.authorizationState == .notDetermined {
            _ = try? await AlarmManager.shared.requestAuthorization()
        }
        await actualizar()
    }

    func actualizar() async {
        #if DEBUG
        // Spec 006: en las capturas de la tienda no se piden permisos ni se muestra su aviso.
        if ModoCaptura.tienda { notificacionesConcedidas = true; alarmasConcedidas = true; return }
        #endif
        let estado = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        notificacionesConcedidas = [.authorized, .provisional, .ephemeral].contains(estado)
        alarmasConcedidas = AlarmManager.shared.authorizationState == .authorized
    }
}
