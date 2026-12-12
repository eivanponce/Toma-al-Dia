# Constitución — TomaAlDia

1. Stack mínimo: Swift + SwiftUI + SwiftData, iOS 26+, solo frameworks de Apple.
   Cero dependencias de terceros: ni `project.yml` ni ningún `Package.swift` declaran paquetes externos.
2. La spec manda: no se escribe código de funcionalidad sin una spec aprobada, y cada RF lo cubre
   al menos un test o una prueba manual escrita. Cualquier cambio entra primero por la spec.
3. Lógica separada de la interfaz: el motor de pautas y de avisos es Swift puro
   (no importa SwiftUI, UIKit ni SwiftData) y recibe la fecha "ahora" como parámetro.
4. Tests primero: toda lógica de negocio tiene tests de Swift Testing escritos
   antes del código, y `./scripts/verificar.sh` pasa en verde antes de cerrar cada tarea.
5. Los datos no salen del dispositivo: sin red propia, sin backend, sin cuentas ni analítica.
   La app no usa URLSession; lo único que se comunica es lo que Apple hace por ella (las compras
   dentro de la app con StoreKit). Su etiqueta de privacidad es "No se recopilan datos".
6. Idioma: identificadores, comentarios, commits, specs y docs en español. Los textos visibles
   de la app van en los catálogos de textos, con el español como idioma base y sus traducciones;
   nunca escritos a mano en las vistas.
