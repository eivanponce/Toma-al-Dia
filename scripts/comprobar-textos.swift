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
    if info["CFBundleDisplayName"] != nombre { errores.append("InfoPlist.xcstrings: CFBundleDisplayName debe ser \"\(nombre)\"") }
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
if !faltan.isEmpty || !errores.isEmpty { exit(1) }
