// swift-tools-version:5.9
// Paquet de la logique pure d'Hora (Foundation seulement) : calcul du temps, formats,
// instantanés partagés avec les widgets. Compilé tel quel dans les cibles Xcode
// (voir project.yml) et testable hors Xcode avec `swift test`, y compris sous Linux.
import PackageDescription

let package = Package(
    name: "HoraCore",
    defaultLocalization: "fr",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "HoraCore", targets: ["HoraCore"])],
    targets: [
        .target(name: "HoraCore", path: "Core"),
        .testTarget(name: "HoraCoreTests", dependencies: ["HoraCore"], path: "Tests/HoraCoreTests"),
    ]
)
