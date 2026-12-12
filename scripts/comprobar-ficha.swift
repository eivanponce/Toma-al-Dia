// Comprueba los textos de la ficha de la App Store (spec 006, RF-8 y RNF-1).
// Uso: swift scripts/comprobar-ficha.swift
import Foundation

let idiomas = ["es-ES", "en-US", "pt-BR", "fr-FR", "de-DE", "it", "ca", "zh-Hans", "zh-Hant", "ja", "ko", "uk", "ru", "pl",
               "cs", "sk", "hr", "ro", "nl-NL", "sv", "da", "no", "fi", "el", "hu", "tr", "hi", "id", "ms", "th", "vi"]
let limites: [(archivo: String, maximo: Int)] = [("nombre", 30), ("subtitulo", 30), ("palabras-clave", 100),
                                                 ("texto-promocional", 170), ("descripcion", 4000)]
/// Promesas médicas y "donación" (RF-8, spec 005 RNF-6b), en minúsculas.
let prohibidas = ["donaci", "donation", "donate", "donar", "dona ", "spende", "donazion", "doação", "doacao",
                  " cura ", " curar", "garantiza", "nunca olvidar", "sustituye a tu médico", "tratamiento médico",
                  " cure", "guarantee", "never forget", "replaces your doctor", "medical treatment"]
let raiz = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("ficha")
var errores: [String] = []

for idioma in idiomas {
    for (archivo, maximo) in limites {
        let url = raiz.appendingPathComponent("\(idioma)/\(archivo).txt")
        guard let texto = try? String(contentsOf: url, encoding: .utf8) else { errores.append("Falta \(idioma)/\(archivo).txt"); continue }
        let limpio = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        if limpio.isEmpty { errores.append("\(idioma)/\(archivo).txt está vacío") }
        if limpio.count > maximo { errores.append("\(idioma)/\(archivo).txt: \(limpio.count) caracteres (máximo \(maximo))") }
        let minusculas = " " + limpio.lowercased() + " "
        for palabra in prohibidas where minusculas.contains(palabra) {
            errores.append("\(idioma)/\(archivo).txt contiene «\(palabra.trimmingCharacters(in: .whitespaces))»")
        }
        if archivo == "nombre", limpio != "Toma al Día" { errores.append("\(idioma)/nombre.txt debe ser «Toma al Día»") }
        if archivo == "palabras-clave", limpio.contains(", ") { errores.append("\(idioma)/palabras-clave.txt: sin espacios tras las comas") }
    }
}
// Nombres de las propinas en los 31 idiomas (para App Store Connect).
if let datos = try? Data(contentsOf: raiz.appendingPathComponent("propinas.json")),
   let propinas = try? JSONSerialization.jsonObject(with: datos) as? [String: [String: [String: String]]] {
    for (producto, porIdioma) in propinas {
        for idioma in idiomas where porIdioma[idioma]?["nombre"]?.isEmpty ?? true {
            errores.append("propinas.json: falta el nombre de \(producto) en \(idioma)")
        }
        for (idioma, textos) in porIdioma where (textos["nombre"]?.count ?? 0) > 30 || (textos["descripcion"]?.count ?? 0) > 45 {
            errores.append("propinas.json: \(producto) en \(idioma) supera los límites (nombre 30, descripción 45)")
        }
    }
    if propinas.count != 4 { errores.append("propinas.json debe tener los 4 productos") }
} else {
    errores.append("Falta o no se puede leer ficha/propinas.json")
}

if errores.isEmpty {
    print("✅ Ficha completa en \(idiomas.count) idiomas, dentro de los límites y sin expresiones prohibidas")
} else {
    print("❌ Ficha:")
    errores.prefix(20).forEach { print("   \($0)") }
    if errores.count > 20 { print("   … y \(errores.count - 20) más") }
    exit(1)
}
