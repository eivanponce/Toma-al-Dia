import Foundation
import MotorDePautas
import Testing
import UIKit
@testable import TomaAlDia

@Suite("Idiomas (spec 004)")
struct IdiomasTests {
    // MARK: RF-4b — calendario gregoriano para calcular

    @Test("Con un calendario budista, los avisos se calculan con el gregoriano")
    func calendarioGregoriano() throws {
        let zona = try #require(TimeZone(identifier: "Asia/Bangkok"))
        let calendario = Calendario.deAvisos(zona: zona, locale: Locale(identifier: "th_TH@calendar=buddhist"))
        #expect(calendario.identifier == .gregorian)
        // "Cada mes desde el 5 de enero de 2026 a las 9:00" cae el 5 de febrero gregoriano.
        let referencia = try #require(calendario.date(from: DateComponents(year: 2026, month: 1, day: 5, hour: 9)))
        let siguiente = CalculadoraDeTomas.siguienteToma(de: .cadaPeriodo(n: 1, unidad: .meses, referencia: referencia),
                                                         despuesDe: referencia, calendario: calendario)
        let partes = calendario.dateComponents([.year, .month, .day, .hour], from: siguiente)
        #expect(partes == DateComponents(year: 2026, month: 2, day: 5, hour: 9))
    }

    // MARK: RF-4, RF-5 — formatos según el iPhone

    @Test("Horas y listas con el formato del idioma y la región")
    func formatos() throws {
        var calendario = Calendar(identifier: .gregorian)
        calendario.timeZone = try #require(TimeZone(identifier: "Europe/Madrid"))
        let nueveDeLaNoche = try #require(calendario.date(from: DateComponents(year: 2026, month: 1, day: 10, hour: 21)))
        #expect(Textos.soloHora(nueveDeLaNoche, calendario: calendario, locale: Locale(identifier: "en_US")).contains("PM"))
        #expect(Textos.soloHora(nueveDeLaNoche, calendario: calendario, locale: Locale(identifier: "de_DE")) == "21:00")

        let dos = [DatosMedicamento(id: UUID(), nombre: "Ibuprofen", dosis: nil, tipo: .notificacion),
                   DatosMedicamento(id: UUID(), nombre: "Paracetamol", dosis: nil, tipo: .notificacion)]
        #expect(Textos.lista(dos, locale: Locale(identifier: "en_US")) == "Ibuprofen and Paracetamol")
        #expect(Textos.lista(dos, locale: Locale(identifier: "de_DE")) == "Ibuprofen und Paracetamol")
    }

    // MARK: RF-6 — plurales

    /// Texto de una clave con cantidad en un idioma concreto, leído del .lproj de ese idioma.
    static func texto(_ idioma: String, _ n: Int, clave: (Int, Bundle, Locale) -> String) throws -> String {
        let ruta = try #require(Bundle.main.path(forResource: idioma, ofType: "lproj"), "Falta \(idioma).lproj")
        let paquete = try #require(Bundle(path: ruta))
        return clave(n, paquete, Locale(identifier: idioma))
    }

    static func cadaHoras(_ n: Int, _ paquete: Bundle, _ locale: Locale) -> String {
        String(localized: "pauta.cadaHoras \(n)", bundle: paquete, locale: locale)
    }

    @Test("Plural en español: «Cada hora» y «Cada 5 horas»")
    func pluralEspanol() throws {
        #expect(try Self.texto("es", 1, clave: Self.cadaHoras) == "Cada hora")
        #expect(try Self.texto("es", 5, clave: Self.cadaHoras) == "Cada 5 horas")
    }

    // MARK: RF-2 — elección de idioma

    @Test("iOS elige el primer idioma preferido que tenga la app, con sus variantes; si no, inglés",
          arguments: [(["ar", "es"], "es"), (["ar"], "en"), (["pt-PT"], "pt-BR"), (["zh-HK"], "zh-Hant"),
                      (["en-GB"], "en"), (["es-MX"], "es"), (["fr-CA"], "fr"), (["de-AT", "en"], "de")])
    func eleccionDeIdioma(preferidos: [String], esperado: String) {
        let elegido = Bundle.preferredLocalizations(from: Bundle.main.localizations, forPreferences: preferidos).first
        #expect(elegido == esperado, "\(preferidos) → \(elegido ?? "nada")")
    }

    @Test("El idioma de reserva de la app es el inglés")
    func idiomaDeReserva() {
        #expect(Bundle.main.developmentLocalization == "en")
    }

    @Test("Plural en ruso (1, 2, 5, 21 horas) y en polaco (1, 2, 5)")
    func pluralesEslavos() throws {
        #expect(try Self.texto("ru", 1, clave: Self.cadaHoras) == "Каждый 1 час")
        #expect(try Self.texto("ru", 2, clave: Self.cadaHoras) == "Каждые 2 часа")
        #expect(try Self.texto("ru", 5, clave: Self.cadaHoras) == "Каждые 5 часов")
        #expect(try Self.texto("ru", 21, clave: Self.cadaHoras) == "Каждый 21 час")
        #expect(try Self.texto("pl", 1, clave: Self.cadaHoras) == "Co godzinę")
        #expect(try Self.texto("pl", 2, clave: Self.cadaHoras) == "Co 2 godziny")
        #expect(try Self.texto("pl", 5, clave: Self.cadaHoras) == "Co 5 godzin")
    }

    // MARK: RNF-4 — el nombre traducido cabe bajo el icono

    /// Ancho útil de la etiqueta bajo un icono de la pantalla de inicio (letra del sistema de 12 pt).
    /// Calibrado en el simulador: «Напоминания» (81,1 pt) cabe entera. Ruso e italiano quedan al límite
    /// (81,3 y 81,8 pt), riesgo aceptado por el autor (spec 004, anexo A).
    static let anchoMaximoBajoIcono: CGFloat = 82

    @Test("Cada nombre traducido cabe bajo el icono", arguments: Bundle.main.localizations.filter { $0 != "Base" })
    func nombreCabeBajoIcono(idioma: String) throws {
        let ruta = try #require(Bundle.main.path(forResource: idioma, ofType: "lproj"))
        let paquete = try #require(Bundle(path: ruta))
        let nombre = paquete.localizedString(forKey: "CFBundleDisplayName", value: nil, table: "InfoPlist")
        #expect(nombre != "CFBundleDisplayName", "\(idioma): sin nombre traducido")
        let ancho = (nombre as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 12)]).width
        #expect(ancho <= Self.anchoMaximoBajoIcono, "\(idioma): «\(nombre)» mide \(Int(ancho)) pt")
    }
}
