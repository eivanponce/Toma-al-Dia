// Comprueba que cada clave de texto usada en el código existe en Localizable.xcstrings (principio 6).
// Uso: swift scripts/comprobar-textos.swift
import Foundation

let raiz = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let catalogoURL = raiz.appendingPathComponent("TomaAlDia/Localizable.xcstrings")
guard let datos = try? Data(contentsOf: catalogoURL),
      let json = try? JSONSerialization.jsonObject(with: datos) as? [String: Any],
      let cadenas = json["strings"] as? [String: Any] else {
    print("❌ No se puede leer \(catalogoURL.path)"); exit(1)
}

/// Sustituye los especificadores (%@, %lld, %1$@…) por "%" para comparar.
func normalizar(_ clave: String) -> String {
    clave.replacingOccurrences(of: #"%(\d+\$)?(@|lld|ld|d|f)"#, with: "%", options: .regularExpression)
}
let claves = Set(cadenas.keys.map(normalizar))

let literal = try! NSRegularExpression(pattern: #"(systemImage(Name)?: |systemName: )?"([a-z][a-zA-Z]*\.[a-zA-Z.]+(?: [^"]*)?)""#)
let interpolacion = try! NSRegularExpression(pattern: #"\\\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)"#)
var faltan: [String] = []
let fuentes = FileManager.default.enumerator(at: raiz.appendingPathComponent("TomaAlDia"), includingPropertiesForKeys: nil)!
for case let url as URL in fuentes where url.pathExtension == "swift" {
    let codigo = try! String(contentsOf: url, encoding: .utf8)
    let rango = NSRange(codigo.startIndex..., in: codigo)
    for coincidencia in literal.matches(in: codigo, range: rango) {
        if coincidencia.range(at: 1).location != NSNotFound { continue } // símbolos SF
        let texto = String(codigo[Range(coincidencia.range(at: 3), in: codigo)!])
        if texto.hasPrefix("com.") || texto.hasSuffix(".caf") { continue }
        let sinInterpolar = interpolacion.stringByReplacingMatches(in: texto, range: NSRange(texto.startIndex..., in: texto), withTemplate: "%")
        if !claves.contains(sinInterpolar) { faltan.append("\(url.lastPathComponent): \(texto)") }
    }
}
if faltan.isEmpty {
    print("✅ Todas las claves de texto están en el catálogo (\(claves.count))")
} else {
    print("❌ Claves sin texto en Localizable.xcstrings:")
    faltan.sorted().forEach { print("   \($0)") }
}

// Spec 003 (C1): el nombre visible es "Toma al Día" y no queda "TomaAlDia" en ningún texto visible.
let nombre = "Toma al Día"
var errores: [String] = []

/// Valores en español de un catálogo .xcstrings.
func valores(de url: URL) -> [String: String]? {
    guard let datos = try? Data(contentsOf: url),
          let json = try? JSONSerialization.jsonObject(with: datos) as? [String: Any],
          let cadenas = json["strings"] as? [String: [String: Any]] else { return nil }
    var resultado: [String: String] = [:]
    for (clave, entrada) in cadenas {
        let unidad = ((entrada["localizations"] as? [String: Any])?["es"] as? [String: Any])?["stringUnit"] as? [String: Any]
        resultado[clave] = unidad?["value"] as? String ?? ""
    }
    return resultado
}

let infoPlist = raiz.appendingPathComponent("TomaAlDia/InfoPlist.xcstrings")
if let info = valores(de: infoPlist) {
    if info["CFBundleDisplayName"] != nombre { errores.append("InfoPlist.xcstrings: CFBundleDisplayName en español debe ser \"\(nombre)\"") }
    if !(info["NSAlarmKitUsageDescription"] ?? "").contains(nombre) { errores.append("InfoPlist.xcstrings: NSAlarmKitUsageDescription debe nombrar \"\(nombre)\"") }
    for (clave, valor) in info where valor.contains("TomaAlDia") { errores.append("InfoPlist.xcstrings: \(clave) contiene \"TomaAlDia\"") }
} else {
    errores.append("Falta TomaAlDia/InfoPlist.xcstrings")
}
for (clave, valor) in valores(de: catalogoURL) ?? [:] where valor.contains("TomaAlDia") {
    errores.append("Localizable.xcstrings: \(clave) contiene \"TomaAlDia\"")
}
let proyecto = (try? String(contentsOf: raiz.appendingPathComponent("project.yml"), encoding: .utf8)) ?? ""
for linea in proyecto.split(separator: "\n") where (linea.contains("CFBundleDisplayName") || linea.contains("UsageDescription")) && linea.contains("TomaAlDia") {
    errores.append("project.yml: \(linea.trimmingCharacters(in: .whitespaces))")
}

if errores.isEmpty {
    print("✅ El nombre visible es \"\(nombre)\" en todos los textos")
} else {
    print("❌ Nombre de la app:")
    errores.forEach { print("   \($0)") }
}
// Spec 004: todos los textos traducidos a todos los idiomas admitidos, con sus formas de plural,
// los mismos especificadores (%@, %lld) que en español y el nombre del anexo A bajo el icono.
let idiomas = ["en", "pt-BR", "fr", "de", "it", "zh-Hans", "zh-Hant", "ja", "uk", "ru", "ca", "cs", "hr", "da", "nl",
               "fi", "el", "hi", "hu", "id", "ko", "ms", "nb", "pl", "ro", "sk", "sv", "th", "tr", "vi"]
let nombresTraducidos: [String: String] = [
    "en": "Dose on Time", "pt-BR": "Dose em Dia", "fr": "Prise à Temps", "de": "Tablettenzeit", "it": "Dose Puntuale",
    "zh-Hans": "按时服药", "zh-Hant": "按時服藥", "ja": "お薬タイム", "uk": "Ліки вчасно", "ru": "Пора принять",
    "ca": "Presa al Dia", "cs": "Léky včas", "hr": "Na vrijeme", "da": "Pilletid", "nl": "Pil op Tijd", "fi": "Lääkeaika",
    "el": "Ώρα χαπιού", "hi": "समय पर दवा", "hu": "Gyógyszeridő", "id": "Minum Obat", "ko": "제때 복용", "ms": "Ubat Tepat",
    "nb": "Pilletid", "pl": "Leki na czas", "ro": "Doza la timp", "sk": "Lieky načas", "sv": "Medicintid",
    "th": "กินยาตรงเวลา", "tr": "İlaç Vakti", "vi": "Uống Thuốc",
]
/// Formas de plural que se exigen para cantidades de 1 a 30 (reglas de CLDR).
func categoriasDePlural(_ idioma: String) -> Set<String> {
    switch idioma {
    case "zh-Hans", "zh-Hant", "ja", "ko", "th", "vi", "id", "ms": ["other"]
    case "ru", "uk", "pl": ["one", "few", "many", "other"]
    case "cs", "sk", "hr", "ro": ["one", "few", "other"]
    default: ["one", "other"]
    }
}
func especificadores(_ texto: String) -> [String] {
    let regex = try! NSRegularExpression(pattern: #"%(\d+\$)?(@|lld|ld|d)"#)
    return regex.matches(in: texto, range: NSRange(texto.startIndex..., in: texto))
        .map { (texto as NSString).substring(with: $0.range) }.map { $0.replacingOccurrences(of: #"\d+\$"#, with: "", options: .regularExpression) }.sorted()
}
var sinTraducir: [String: Int] = [:]
for archivo in ["TomaAlDia/Localizable.xcstrings", "TomaAlDia/InfoPlist.xcstrings"] {
    guard let datos = try? Data(contentsOf: raiz.appendingPathComponent(archivo)),
          let json = try? JSONSerialization.jsonObject(with: datos) as? [String: Any],
          let cadenas = json["strings"] as? [String: [String: Any]] else { errores.append("No se puede leer \(archivo)"); continue }
    for (clave, entrada) in cadenas {
        let localizaciones = entrada["localizations"] as? [String: [String: Any]] ?? [:]
        let base = localizaciones["es"] ?? [:]
        let esPlural = ((base["variations"] as? [String: Any])?["plural"]) != nil
        let referencia = (base["stringUnit"] as? [String: Any])?["value"] as? String
            ?? (((base["variations"] as? [String: Any])?["plural"] as? [String: Any])?["other"] as? [String: Any])
                .flatMap { ($0["stringUnit"] as? [String: Any])?["value"] as? String } ?? ""
        for idioma in idiomas {
            let loc = localizaciones[idioma] ?? [:]
            var valores: [String] = []
            if esPlural {
                let formas = ((loc["variations"] as? [String: Any])?["plural"] as? [String: [String: Any]]) ?? [:]
                for categoria in categoriasDePlural(idioma) {
                    let unidad = formas[categoria]?["stringUnit"] as? [String: Any]
                    if unidad?["state"] as? String == "translated", let v = unidad?["value"] as? String { valores.append(v) }
                    else { sinTraducir[idioma, default: 0] += 1 }
                }
            } else {
                let unidad = loc["stringUnit"] as? [String: Any]
                if unidad?["state"] as? String == "translated", let v = unidad?["value"] as? String { valores.append(v) }
                else { sinTraducir[idioma, default: 0] += 1 }
            }
            // En las formas "one" puede faltar el número ("Cada hora"): solo se compara la forma completa.
            if let v = valores.last, !v.isEmpty, especificadores(v) != especificadores(referencia), !esPlural {
                errores.append("\(archivo) [\(idioma)] \(clave): los especificadores no coinciden con el español")
            }
            if clave == "CFBundleDisplayName", let v = valores.first, v != nombresTraducidos[idioma] {
                errores.append("InfoPlist.xcstrings [\(idioma)]: CFBundleDisplayName debe ser \"\(nombresTraducidos[idioma] ?? "?")\" (anexo A)")
            }
        }
    }
}
if !sinTraducir.isEmpty {
    errores.append("Faltan traducciones (spec 004, RNF-1): " + sinTraducir.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }.joined(separator: ", "))
}

if errores.isEmpty {
    print("✅ Traducciones completas en \(idiomas.count + 1) idiomas")
} else {
    print("❌ Idiomas:")
    errores.prefix(15).forEach { print("   \($0)") }
    if errores.count > 15 { print("   … y \(errores.count - 15) más") }
}
if !faltan.isEmpty || !errores.isEmpty { exit(1) }
