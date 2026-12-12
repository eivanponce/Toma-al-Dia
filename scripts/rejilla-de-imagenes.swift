// Monta varias capturas en una rejilla (para revisar de un vistazo). Spec 004, RNF-2.
// Uso: swift scripts/rejilla-de-imagenes.swift columnas salida.png entrada1.png entrada2.png …
import AppKit
let args = Array(CommandLine.arguments.dropFirst())
guard args.count >= 3, let columnas = Int(args[0]) else { print("Uso: columnas salida.png imagenes…"); exit(1) }
let imagenes = args.dropFirst(2).compactMap { NSImage(contentsOfFile: $0) }
guard let primera = imagenes.first else { exit(1) }
let (w, h) = (primera.size.width, primera.size.height)
let filas = (imagenes.count + columnas - 1) / columnas
let total = NSImage(size: NSSize(width: w * CGFloat(columnas), height: h * CGFloat(filas)))
total.lockFocus()
NSColor.black.setFill(); NSRect(origin: .zero, size: total.size).fill()
for (i, imagen) in imagenes.enumerated() {
    let fila = i / columnas, columna = i % columnas
    imagen.draw(in: NSRect(x: CGFloat(columna) * w, y: CGFloat(filas - 1 - fila) * h, width: w, height: h))
}
total.unlockFocus()
let datos = NSBitmapImageRep(data: total.tiffRepresentation!)!.representation(using: .png, properties: [:])!
try datos.write(to: URL(fileURLWithPath: args[1]))
