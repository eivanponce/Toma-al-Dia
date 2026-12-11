import Foundation
import MotorDePautas
import SwiftData
import Testing
@testable import TomaAlDia

@MainActor
func contenedorEnMemoria() throws -> ModelContainer {
    try ModelContainer(for: Medicamento.self, Alternancia.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
}

let referenciaFija = Date(timeIntervalSince1970: 1_768_032_000) // 10-1-2026 08:00 UTC

@MainActor
@Suite("Conversión de SwiftData al motor")
struct ConversionTests {
    /// Se guarda en una propiedad: si el contenedor se libera, su contexto deja de ser válido.
    let contenedor: ModelContainer

    init() throws { contenedor = try contenedorEnMemoria() }

    @Test("Cada tipo de pauta se convierte en su entrada de plan")
    func tiposDePauta() throws {
        let contexto = contenedor.mainContext
        let diaria = Medicamento(nombre: "Diaria", dosis: "1", tipoAviso: .notificacion, creado: referenciaFija)
        diaria.asignar(.diaria(horas: [HoraDelDia(hora: 21, minuto: 0), HoraDelDia(hora: 9, minuto: 30)]))
        let horas = Medicamento(nombre: "Horas", dosis: nil, tipoAviso: .alarma, creado: referenciaFija)
        horas.asignar(.cadaHoras(n: 8, referencia: referenciaFija))
        let mensual = Medicamento(nombre: "Mensual", dosis: nil, tipoAviso: .notificacion, creado: referenciaFija)
        mensual.asignar(.cadaPeriodo(n: 1, unidad: .meses, referencia: referenciaFija))
        [diaria, horas, mensual].forEach(contexto.insert)
        try contexto.save()

        let entradas = Conversion.entradas(medicamentos: [diaria, horas, mensual], alternancias: [])
        #expect(entradas == [
            .medicamento(diaria.datos, .diaria(horas: [HoraDelDia(hora: 9, minuto: 30), HoraDelDia(hora: 21, minuto: 0)])),
            .medicamento(horas.datos, .cadaHoras(n: 8, referencia: referenciaFija)),
            .medicamento(mensual.datos, .cadaPeriodo(n: 1, unidad: .meses, referencia: referenciaFija)),
        ])
    }

    @Test("Una alternancia se convierte con sus medicamentos en orden y no como sueltos")
    func alternancia() throws {
        let contexto = contenedor.mainContext
        let alternancia = Alternancia(intervaloHoras: 4, referencia: referenciaFija, ordenQueEmpieza: 1, creado: referenciaFija)
        let ibu = Medicamento(nombre: "Ibuprofeno", dosis: nil, tipoAviso: .alarma, creado: referenciaFija)
        let para = Medicamento(nombre: "Paracetamol", dosis: nil, tipoAviso: .notificacion, creado: referenciaFija)
        contexto.insert(alternancia); contexto.insert(ibu); contexto.insert(para)
        para.unir(a: alternancia, orden: 1)
        ibu.unir(a: alternancia, orden: 0)
        try contexto.save()

        let entradas = Conversion.entradas(medicamentos: [para, ibu], alternancias: [alternancia])
        #expect(entradas == [.alternancia([ibu.datos, para.datos],
                                          PautaAlternancia(intervaloHoras: 4, referencia: referenciaFija, ordenQueEmpieza: 1))])
    }

    @Test("Borrar una alternancia borra sus dos medicamentos (RF-13)")
    func borrarAlternancia() throws {
        let contexto = contenedor.mainContext
        let alternancia = Alternancia(intervaloHoras: 4, referencia: referenciaFija, ordenQueEmpieza: 0, creado: referenciaFija)
        let a = Medicamento(nombre: "A", dosis: nil, tipoAviso: .alarma, creado: referenciaFija)
        let b = Medicamento(nombre: "B", dosis: nil, tipoAviso: .alarma, creado: referenciaFija)
        contexto.insert(alternancia); contexto.insert(a); contexto.insert(b)
        a.unir(a: alternancia, orden: 0)
        b.unir(a: alternancia, orden: 1)
        try contexto.save()

        contexto.delete(alternancia)
        try contexto.save()
        #expect(try contexto.fetch(FetchDescriptor<Medicamento>()).isEmpty)
    }

    @Test("Un medicamento pendiente de pauta (RF-14) no se planifica")
    func pendienteDePauta() throws {
        let contexto = contenedor.mainContext
        let alternancia = Alternancia(intervaloHoras: 4, referencia: referenciaFija, ordenQueEmpieza: 0, creado: referenciaFija)
        let otro = Medicamento(nombre: "Otro", dosis: nil, tipoAviso: .alarma, creado: referenciaFija)
        contexto.insert(alternancia); contexto.insert(otro)
        otro.unir(a: alternancia, orden: 1)
        otro.alternancia = nil
        contexto.delete(alternancia)
        try contexto.save()
        #expect(Conversion.entradas(medicamentos: [otro], alternancias: []).isEmpty)
        #expect(try contexto.fetch(FetchDescriptor<Medicamento>()).count == 1)
    }
}
