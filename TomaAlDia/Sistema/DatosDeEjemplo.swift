#if DEBUG
// Spec 006 (RF-3): solo en desarrollo; la versión final no lo incluye.
import Foundation
import MotorDePautas
import SwiftData

/// Datos de ejemplo para las capturas del simulador (`-datosDeEjemplo`).
enum DatosDeEjemplo {
    @MainActor
    static func cargar(en contexto: ModelContext, ahora: Date) {
        let calendario = Calendario.deAvisos()
        let referencia = truncarAlMinuto(ahora, calendario: calendario).addingTimeInterval(-3600)

        // Spec 006 (RF-9): nombres y dosis en el idioma de la captura.
        let t = Self.textos[ModoCaptura.idioma] ?? Self.textos["en"]!
        let omeprazol = Medicamento(nombre: t[0], dosis: "20 mg", tipoAviso: .notificacion, creado: ahora)
        omeprazol.asignar(.diaria(horas: [HoraDelDia(hora: 8, minuto: 30)]))
        let antibiotico = Medicamento(nombre: t[1], dosis: "500 mg", tipoAviso: .alarma, creado: ahora)
        antibiotico.asignar(.cadaHoras(n: 8, referencia: referencia))
        let vitamina = Medicamento(nombre: t[2], dosis: t[5], tipoAviso: .notificacion, creado: ahora)
        vitamina.asignar(.cadaPeriodo(n: 1, unidad: .meses, referencia: referencia.addingTimeInterval(5 * 86400)))

        let alternancia = Alternancia(intervaloHoras: 4, referencia: referencia, ordenQueEmpieza: 0, creado: ahora)
        let ibuprofeno = Medicamento(nombre: t[3], dosis: "600 mg", tipoAviso: .alarma, creado: ahora)
        let paracetamol = Medicamento(nombre: t[4], dosis: "1 g", tipoAviso: .notificacion, creado: ahora)
        [omeprazol, antibiotico, vitamina, ibuprofeno, paracetamol].forEach(contexto.insert)
        contexto.insert(alternancia)
        ibuprofeno.unir(a: alternancia, orden: 0)
        paracetamol.unir(a: alternancia, orden: 1)
        try? contexto.save()
    }

    /// Omeprazol, amoxicilina, vitamina D, ibuprofeno, paracetamol y "1 ampolla" en cada idioma.
    static let textos: [String: [String]] = [
        "es": ["Omeprazol", "Amoxicilina", "Vitamina D", "Ibuprofeno", "Paracetamol", "1 ampolla"],
        "en": ["Omeprazole", "Amoxicillin", "Vitamin D", "Ibuprofen", "Paracetamol", "1 vial"],
        "pt-BR": ["Omeprazol", "Amoxicilina", "Vitamina D", "Ibuprofeno", "Paracetamol", "1 ampola"],
        "fr": ["Oméprazole", "Amoxicilline", "Vitamine D", "Ibuprofène", "Paracétamol", "1 ampoule"],
        "de": ["Omeprazol", "Amoxicillin", "Vitamin D", "Ibuprofen", "Paracetamol", "1 Ampulle"],
        "it": ["Omeprazolo", "Amoxicillina", "Vitamina D", "Ibuprofene", "Paracetamolo", "1 fiala"],
        "ca": ["Omeprazol", "Amoxicil·lina", "Vitamina D", "Ibuprofèn", "Paracetamol", "1 ampolla"],
        "zh-Hans": ["奥美拉唑", "阿莫西林", "维生素D", "布洛芬", "对乙酰氨基酚", "1支"],
        "zh-Hant": ["奧美拉唑", "阿莫西林", "維生素D", "布洛芬", "乙醯胺酚", "1支"],
        "ja": ["オメプラゾール", "アモキシシリン", "ビタミンD", "イブプロフェン", "アセトアミノフェン", "1アンプル"],
        "ko": ["오메프라졸", "아목시실린", "비타민 D", "이부프로펜", "아세트아미노펜", "1앰플"],
        "uk": ["Омепразол", "Амоксицилін", "Вітамін D", "Ібупрофен", "Парацетамол", "1 ампула"],
        "ru": ["Омепразол", "Амоксициллин", "Витамин D", "Ибупрофен", "Парацетамол", "1 ампула"],
        "pl": ["Omeprazol", "Amoksycylina", "Witamina D", "Ibuprofen", "Paracetamol", "1 ampułka"],
        "cs": ["Omeprazol", "Amoxicilin", "Vitamin D", "Ibuprofen", "Paracetamol", "1 ampule"],
        "sk": ["Omeprazol", "Amoxicilín", "Vitamín D", "Ibuprofén", "Paracetamol", "1 ampulka"],
        "hr": ["Omeprazol", "Amoksicilin", "Vitamin D", "Ibuprofen", "Paracetamol", "1 ampula"],
        "ro": ["Omeprazol", "Amoxicilină", "Vitamina D", "Ibuprofen", "Paracetamol", "1 fiolă"],
        "nl": ["Omeprazol", "Amoxicilline", "Vitamine D", "Ibuprofen", "Paracetamol", "1 ampul"],
        "sv": ["Omeprazol", "Amoxicillin", "D-vitamin", "Ibuprofen", "Paracetamol", "1 ampull"],
        "da": ["Omeprazol", "Amoxicillin", "D-vitamin", "Ibuprofen", "Paracetamol", "1 ampul"],
        "nb": ["Omeprazol", "Amoksicillin", "D-vitamin", "Ibuprofen", "Paracetamol", "1 ampulle"],
        "fi": ["Omepratsoli", "Amoksisilliini", "D-vitamiini", "Ibuprofeeni", "Parasetamoli", "1 ampulli"],
        "el": ["Ομεπραζόλη", "Αμοξικιλλίνη", "Βιταμίνη D", "Ιβουπροφαίνη", "Παρακεταμόλη", "1 αμπούλα"],
        "hu": ["Omeprazol", "Amoxicillin", "D-vitamin", "Ibuprofen", "Paracetamol", "1 ampulla"],
        "tr": ["Omeprazol", "Amoksisilin", "D Vitamini", "İbuprofen", "Parasetamol", "1 ampul"],
        "hi": ["ओमेप्राज़ोल", "एमोक्सिसिलिन", "विटामिन D", "आइबुप्रोफ़ेन", "पैरासिटामोल", "1 एम्पूल"],
        "id": ["Omeprazol", "Amoksisilin", "Vitamin D", "Ibuprofen", "Parasetamol", "1 ampul"],
        "ms": ["Omeprazol", "Amoksisilin", "Vitamin D", "Ibuprofen", "Parasetamol", "1 ampul"],
        "th": ["โอเมพราโซล", "อะม็อกซีซิลลิน", "วิตามินดี", "ไอบูโพรเฟน", "พาราเซตามอล", "1 หลอด"],
        "vi": ["Omeprazol", "Amoxicillin", "Vitamin D", "Ibuprofen", "Paracetamol", "1 ống"],
    ]
}
#endif
