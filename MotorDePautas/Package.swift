// swift-tools-version: 6.2
// Motor de pautas y avisos: Swift puro, sin SwiftUI, UIKit ni SwiftData (constitución, principio 3).
import PackageDescription

let paquete = Package(
    name: "MotorDePautas",
    defaultLocalization: "es",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "MotorDePautas", targets: ["MotorDePautas"])
    ],
    targets: [
        .target(name: "MotorDePautas"),
        .testTarget(name: "MotorDePautasTests", dependencies: ["MotorDePautas"])
    ]
)
