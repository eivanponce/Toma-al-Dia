import SwiftData
import SwiftUI
import UserNotifications

@main
struct TomaAlDiaApp: App {
    private let contenedor: ModelContainer
    @State private var entorno: EntornoApp
    @Environment(\.scenePhase) private var fase

    init() {
        // "-datosDeEjemplo": base de datos en memoria con ejemplos (capturas y pruebas manuales). Solo en desarrollo.
        #if DEBUG
        let ejemplo = ProcessInfo.processInfo.arguments.contains("-datosDeEjemplo")
        #else
        let ejemplo = false
        #endif
        let configuracion = ModelConfiguration(isStoredInMemoryOnly: ejemplo)
        do {
            contenedor = try ModelContainer(for: Medicamento.self, Alternancia.self, configurations: configuracion)
        } catch {
            fatalError("No se pudo abrir la base de datos: \(error)")
        }
        #if DEBUG
        if ejemplo { DatosDeEjemplo.cargar(en: contenedor.mainContext, ahora: .now) }
        #endif
        UNUserNotificationCenter.current().delegate = DelegadoDeNotificaciones.compartido
        _entorno = State(initialValue: EntornoApp(contexto: contenedor.mainContext))
    }

    var body: some Scene {
        WindowGroup {
            VistaPrincipal()
                .environment(entorno)
        }
        .modelContainer(contenedor)
        .onChange(of: fase, initial: true) { _, nueva in
            switch nueva {
            case .active:
                Task { await entorno.alActivarse() }
            case .background:
                RefrescoEnSegundoPlano.solicitar(ahora: entorno.reloj.ahora())
            default:
                break
            }
        }
        .backgroundTask(.appRefresh(RefrescoEnSegundoPlano.identificador)) {
            await entorno.replanificador.replanificar()
            await RefrescoEnSegundoPlano.solicitar(ahora: entorno.reloj.ahora())
        }
    }
}
