// Dibuja un SVG en PNG con AppKit (incluido en macOS). Spec 002 (icono) y spec 003 (logo redondeado).
// Uso: swift scripts/renderizar-svg.swift origen.svg destino.png lado [--redondeado] [--opaco]
//   --redondeado  recorta con esquinas redondeadas (radio 22,5 % del lado) y deja transparente el resto
//   --opaco       sin canal alfa (requisito de la App Store para el icono)
import AppKit
import ImageIO

let argumentos = CommandLine.arguments
guard argumentos.count >= 4, let lado = Int(argumentos[3]),
      let imagen = NSImage(contentsOf: URL(fileURLWithPath: argumentos[1])) else {
    print("Uso: swift scripts/renderizar-svg.swift origen.svg destino.png lado [--redondeado] [--opaco]"); exit(1)
}
let redondeado = argumentos.contains("--redondeado")
let opaco = argumentos.contains("--opaco")

// Siempre se dibuja con alfa (AppKit no dibuja bien en lienzos RGB sin alfa); --opaco lo quita al final.
guard let lienzo = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: lado, pixelsHigh: lado,
                                    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                    isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { exit(1) }
lienzo.size = NSSize(width: lado, height: lado)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: lienzo)
NSGraphicsContext.current?.imageInterpolation = .high
let marco = NSRect(x: 0, y: 0, width: lado, height: lado)
if redondeado {
    let radio = CGFloat(lado) * 0.225
    NSBezierPath(roundedRect: marco, xRadius: radio, yRadius: radio).addClip()
}
imagen.draw(in: marco, from: .zero, operation: .sourceOver, fraction: 1)
NSGraphicsContext.restoreGraphicsState()

let destino = URL(fileURLWithPath: argumentos[2])
if opaco {
    // Copia sin canal alfa: contexto RGB "noneSkipLast" y PNG escrito con ImageIO.
    guard let origen = lienzo.cgImage,
          let contexto = CGContext(data: nil, width: lado, height: lado, bitsPerComponent: 8, bytesPerRow: 0,
                                   space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                   bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { exit(1) }
    contexto.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    contexto.fill(CGRect(x: 0, y: 0, width: lado, height: lado))
    contexto.draw(origen, in: CGRect(x: 0, y: 0, width: lado, height: lado))
    guard let sinAlfa = contexto.makeImage(),
          let archivo = CGImageDestinationCreateWithURL(destino as CFURL, "public.png" as CFString, 1, nil) else { exit(1) }
    CGImageDestinationAddImage(archivo, sinAlfa, nil)
    guard CGImageDestinationFinalize(archivo) else { exit(1) }
} else {
    guard let png = lienzo.representation(using: .png, properties: [:]) else { exit(1) }
    try png.write(to: destino)
}
