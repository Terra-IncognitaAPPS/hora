import HoraCore
import SwiftUI

/// Les spécifications typographiques des styles, reprises des maquettes validées
/// (`design/maquettes/index.html`). Les tailles sont celles du petit widget ; les faces les
/// multiplient par un facteur d'échelle.
enum StyleBook {
    /// Styles plein cadre (troisième planche).
    enum Manifeste {
        static let fill = TypeSpec(face: .archivo, weight: 900, width: 62, uppercase: true)
        static let number = TypeSpec(face: .archivo, weight: 900, width: 62, features: ["tnum", "lnum"], trackingEm: -0.02)
        static let unit = TypeSpec(face: .archivo, weight: 700, width: 75, features: ["tnum"], trackingEm: 0.1, uppercase: true)
        static let timer = TypeSpec(face: .archivo, weight: 700, width: 75, features: ["tnum", "lnum"], trackingEm: 0.02)
    }

    enum Contour {
        static let fill = TypeSpec(face: .unbounded, weight: 900, lowercase: true)
        static let number = TypeSpec(face: .unbounded, weight: 900, features: ["tnum"], trackingEm: -0.05)
        static let timer = TypeSpec(face: .unbounded, weight: 400, features: ["tnum"], trackingEm: -0.01)
    }

    enum Defonce {
        static let fill = TypeSpec(face: .bebas, uppercase: true)
        static let number = TypeSpec(face: .bebas)
        static let timer = TypeSpec(face: .bebas, trackingEm: 0.04)
    }

    enum Debord {
        static let number = TypeSpec(face: .interTight, weight: 800, features: ["tnum"], trackingEm: -0.07)
        static let motto = TypeSpec(face: .interTight, weight: 600, features: ["tnum"], trackingEm: 0.18, uppercase: true)
        static let timer = TypeSpec(face: .interTight, weight: 500, features: ["tnum"])
    }

    enum MotAMot {
        static let fill = TypeSpec(face: .archivo, weight: 850, width: 62, uppercase: true)
        static let top = TypeSpec(face: .archivo, weight: 700, width: 75, features: ["tnum", "lnum"], trackingEm: 0.12, uppercase: true)
    }

    enum Affiche {
        static let motto = TypeSpec(face: .archivo, weight: 600, width: 100, features: ["tnum"], trackingEm: 0.32, uppercase: true)
        static let number = TypeSpec(face: .archivo, weight: 850, width: 62, features: ["tnum", "lnum"], trackingEm: -0.02)
        static let unit = TypeSpec(face: .archivo, weight: 700, width: 75, features: ["tnum"], trackingEm: 0.06, uppercase: true)
        static let timer = TypeSpec(face: .archivo, weight: 600, width: 62, features: ["tnum", "lnum"], trackingEm: 0.01)
        static let arrival = TypeSpec(face: .archivo, weight: 850, width: 62, features: ["tnum"], uppercase: true)
        static let date = TypeSpec(face: .archivo, weight: 700, width: 75, features: ["tnum"], trackingEm: 0.06, uppercase: true)
    }

    enum Signal {
        static let motto = TypeSpec(face: .bebas, trackingEm: 0.06, uppercase: true)
        static let number = TypeSpec(face: .bebas, trackingEm: 0.01)
        static let unit = TypeSpec(face: .bebas, trackingEm: 0.12, uppercase: true)
        static let timer = TypeSpec(face: .bebas, trackingEm: 0.06)
        static let arrival = TypeSpec(face: .bebas, uppercase: true)
        static let date = TypeSpec(face: .bebas, trackingEm: 0.06, uppercase: true)
    }

    enum Large {
        static let motto = TypeSpec(face: .unbounded, weight: 400, features: ["tnum"], trackingEm: 0.01, lowercase: true)
        static let number = TypeSpec(face: .unbounded, weight: 800, features: ["tnum"], trackingEm: -0.05)
        static let unit = TypeSpec(face: .unbounded, weight: 300, features: ["tnum"])
        static let timer = TypeSpec(face: .unbounded, weight: 300, features: ["tnum"], trackingEm: -0.02)
        static let arrival = TypeSpec(face: .unbounded, weight: 800, features: ["tnum"], trackingEm: -0.05, lowercase: true)
        static let date = TypeSpec(face: .unbounded, weight: 300, features: ["tnum"])
    }

    enum Didone {
        static let motto = TypeSpec(face: .bodoni, weight: 500, opticalSize: 6, trackingEm: 0.28, uppercase: true)
        static let number = TypeSpec(face: .bodoni, weight: 500, opticalSize: 96, features: ["lnum", "tnum"], trackingEm: -0.01)
        static let unit = TypeSpec(face: .bodoniItalic, weight: 400, opticalSize: 18, features: ["lnum", "tnum"])
        static let timer = TypeSpec(face: .bodoni, weight: 400, opticalSize: 14, features: ["lnum", "tnum"], trackingEm: 0.06)
        static let arrival = TypeSpec(face: .bodoniItalic, weight: 400, opticalSize: 30)
        static let date = TypeSpec(face: .bodoni, weight: 400, opticalSize: 6, features: ["lnum", "tnum"], trackingEm: 0.24, uppercase: true)
    }

    enum Grotesque {
        static let motto = TypeSpec(face: .interTight, weight: 600, trackingEm: 0.2, uppercase: true)
        static let number = TypeSpec(face: .interTight, weight: 600, features: ["tnum"], trackingEm: -0.055)
        static let unit = TypeSpec(face: .interTight, weight: 500, features: ["tnum"])
        static let timer = TypeSpec(face: .interTight, weight: 500, features: ["tnum"], trackingEm: -0.01)
        static let arrival = TypeSpec(face: .interTight, weight: 600, features: ["tnum"], trackingEm: -0.035)
        static let date = TypeSpec(face: .interTight, weight: 500, features: ["tnum"])
    }

    enum Machine {
        static let motto = TypeSpec(face: .plexMonoMedium, features: ["zero"], trackingEm: 0.06, uppercase: true)
        static let number = TypeSpec(face: .plexMonoMedium, features: ["zero"], trackingEm: -0.04)
        static let unit = TypeSpec(face: .plexMono, features: ["zero"], trackingEm: 0.06)
        static let timer = TypeSpec(face: .plexMono, features: ["zero"], trackingEm: -0.02)
        static let arrival = TypeSpec(face: .plexMonoMedium, features: ["zero"])
        static let date = TypeSpec(face: .plexMono, features: ["zero"])
    }

    enum Editorial {
        static let motto = TypeSpec(face: .garamondItalic, weight: 400, features: ["onum", "tnum"], trackingEm: 0.01)
        static let number = TypeSpec(face: .garamond, weight: 400, features: ["onum", "tnum"])
        static let unit = TypeSpec(face: .garamond, weight: 400, features: ["smcp", "onum"], trackingEm: 0.14)
        static let timer = TypeSpec(face: .garamond, weight: 400, features: ["onum", "tnum"], trackingEm: 0.04)
        static let arrival = TypeSpec(face: .garamondItalic, weight: 400, features: ["onum"])
        static let date = TypeSpec(face: .garamond, weight: 400, features: ["smcp", "onum", "tnum"], trackingEm: 0.12)
    }
}

// MARK: - Couleurs

/// Les couleurs d'une face : un fond uni, une seule couleur de texte, un accent facultatif.
struct FaceColors {
    var background: Color
    var ink: Color
    var accent: Color
    var accentOn: Bool
    /// Ton sur ton : le fond légèrement tiré vers le texte (styles plein cadre).
    var texture: Color = .primary.opacity(0.22)

    /// La devise : plus discrète que le nombre, ou dans l'accent s'il est activé.
    var motto: Color { accentOn ? accent : ink.opacity(0.72) }

    /// Rendu monochrome imposé par le système (écran verrouillé, écran d'accueil teinté, bureau du Mac).
    static let systemTinted = FaceColors(background: .clear, ink: .primary, accent: .primary, accentOn: false)
}

enum StylePalette {
    /// Les couleurs effectives d'un compteur, avec les surcharges éventuelles d'un widget.
    static func colors(for snapshot: CountdownSnapshot, style: StyleID? = nil, tone: Tone? = nil,
                       paletteID: String? = nil, scheme: ColorScheme) -> FaceColors {
        let tone = tone ?? snapshot.tone
        let dark = switch tone {
        case .light: false
        case .dark: true
        case .system: scheme == .dark
        }
        return colors(for: snapshot, style: style, dark: dark, paletteID: paletteID)
    }

    static func colors(for snapshot: CountdownSnapshot, style: StyleID? = nil, dark: Bool,
                       paletteID: String? = nil) -> FaceColors {
        let resolved = PaletteLibrary.resolve(style: style ?? snapshot.style,
                                              paletteID: paletteID ?? snapshot.paletteID,
                                              custom: snapshot.customColors, dark: dark)
        return FaceColors(resolved, accentOn: snapshot.accent)
    }

    /// Couleurs d'une palette nommée, hors de tout compteur (aperçus, état vide).
    static func colors(paletteID: String, dark: Bool, accent: Bool = false) -> FaceColors {
        let palette = PaletteLibrary.palette(id: paletteID) ?? PaletteLibrary.all[0]
        return FaceColors(palette.colors(dark: dark), accentOn: accent)
    }
}

extension FaceColors {
    init(_ colors: PaletteColors, accentOn: Bool) {
        self.init(background: Color(hex: UInt32(colors.background)),
                  ink: Color(hex: UInt32(colors.ink)),
                  accent: Color(hex: UInt32(colors.accent)),
                  accentOn: accentOn,
                  texture: Color(hex: UInt32(colors.texture)))
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}

// MARK: - Libellés de l'interface

extension StyleID {
    var displayName: String {
        switch self {
        case .manifeste: "Manifeste"
        case .contour: "Contour"
        case .defonce: "Défonce"
        case .debord: "Débord"
        case .motamot: "Mot à mot"
        case .affiche: "Affiche"
        case .signal: "Signalétique"
        case .large: "Large"
        case .didone: "Didone"
        case .grotesque: "Grotesque"
        case .machine: "Machine"
        case .editorial: "Éditorial"
        }
    }
}

extension Tone {
    var displayName: String {
        switch self {
        case .light: "Clair"
        case .dark: "Sombre"
        case .system: "Système"
        }
    }
}

extension Direction {
    var displayName: String {
        switch self {
        case .until: "À rebours"
        case .since: "Depuis"
        }
    }
}

extension Precision {
    var displayName: String {
        switch self {
        case .days: "Jours"
        case .daysHours: "Jours et heures"
        case .full: "Complet"
        case .weeksDays: "Semaines et jours"
        }
    }
}
