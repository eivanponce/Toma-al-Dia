// Cuenta los colores distintos en una rejilla de 16 × 16 puntos de una imagen.
// Lo usa comprobar-recursos.sh para detectar un icono vacío (de un solo color).
import AppKit
guard CommandLine.arguments.count == 2,
      let imagen = NSImage(contentsOfFile: CommandLine.arguments[1]),
      let datos = imagen.tiffRepresentation, let mapa = NSBitmapImageRep(data: datos) else { print(0); exit(0) }
var colores = Set<String>()
for i in 0..<16 { for j in 0..<16 {
    let x = mapa.pixelsWide * (2 * i + 1) / 32, y = mapa.pixelsHigh * (2 * j + 1) / 32
    if let c = mapa.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) {
        colores.insert(String(format: "%.2f-%.2f-%.2f", c.redComponent, c.greenComponent, c.blueComponent))
    }
}}
print(colores.count)
