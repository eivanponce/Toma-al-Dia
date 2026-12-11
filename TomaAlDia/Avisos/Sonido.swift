import ActivityKit
import AVFoundation
import Foundation
import MotorDePautas
import UserNotifications

/// Spec 002: un sonido propio por tipo de aviso; si no se puede usar, el del sistema (RF-1–4).
enum Sonido {
    /// iOS no reproduce sonidos de aviso de más de 30 segundos.
    static let duracionMaxima: TimeInterval = 30

    /// Nombres fijos dentro de la app: renombrar un original no cambia los avisos.
    static func nombreDeArchivo(para tipo: TipoAviso) -> String {
        switch tipo {
        case .notificacion: "toma_aviso.caf"
        case .alarma: "toma_alarma.caf"
        }
    }

    /// Existe, se puede leer y dura como mucho 30 segundos.
    static func esUtilizable(_ url: URL) -> Bool {
        guard let archivo = try? AVAudioFile(forReading: url) else { return false }
        let duracion = Double(archivo.length) / archivo.processingFormat.sampleRate
        return duracion > 0 && duracion <= duracionMaxima
    }

    static func disponible(para tipo: TipoAviso) -> Bool {
        guard let url = Bundle.main.url(forResource: nombreDeArchivo(para: tipo), withExtension: nil) else { return false }
        return esUtilizable(url)
    }

    /// Notificaciones de tomas y recordatorio "Abre TomaAlDia…" (RF-1, RF-4).
    static var notificacion: UNNotificationSound {
        disponible(para: .notificacion)
            ? UNNotificationSound(named: UNNotificationSoundName(nombreDeArchivo(para: .notificacion)))
            : .default
    }

    /// Alarmas (RF-2).
    static var alarma: AlertConfiguration.AlertSound {
        disponible(para: .alarma) ? .named(nombreDeArchivo(para: .alarma)) : .default
    }
}
