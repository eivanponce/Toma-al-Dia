import Foundation
import MotorDePautas
import SwiftData

/// Datos de ejemplo para las capturas del simulador (`-datosDeEjemplo`).
enum DatosDeEjemplo {
    @MainActor
    static func cargar(en contexto: ModelContext, ahora: Date) {
        let calendario = Calendar.autoupdatingCurrent
        let referencia = truncarAlMinuto(ahora, calendario: calendario).addingTimeInterval(-3600)

        let omeprazol = Medicamento(nombre: "Omeprazol", dosis: "20 mg", tipoAviso: .notificacion, creado: ahora)
        omeprazol.asignar(.diaria(horas: [HoraDelDia(hora: 8, minuto: 30)]))
        let antibiotico = Medicamento(nombre: "Amoxicilina", dosis: "500 mg", tipoAviso: .alarma, creado: ahora)
        antibiotico.asignar(.cadaHoras(n: 8, referencia: referencia))
        let vitamina = Medicamento(nombre: "Vitamina D", dosis: "1 ampolla", tipoAviso: .notificacion, creado: ahora)
        vitamina.asignar(.cadaPeriodo(n: 1, unidad: .meses, referencia: referencia.addingTimeInterval(5 * 86400)))

        let alternancia = Alternancia(intervaloHoras: 4, referencia: referencia, ordenQueEmpieza: 0, creado: ahora)
        let ibuprofeno = Medicamento(nombre: "Ibuprofeno", dosis: "600 mg", tipoAviso: .alarma, creado: ahora)
        let paracetamol = Medicamento(nombre: "Paracetamol", dosis: "1 g", tipoAviso: .notificacion, creado: ahora)
        [omeprazol, antibiotico, vitamina, ibuprofeno, paracetamol].forEach(contexto.insert)
        contexto.insert(alternancia)
        ibuprofeno.unir(a: alternancia, orden: 0)
        paracetamol.unir(a: alternancia, orden: 1)
        try? contexto.save()
    }
}
