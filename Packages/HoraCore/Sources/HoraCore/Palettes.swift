import Foundation

/// Trois couleurs : un fond uni, une seule couleur de texte, un accent discret. En 0xRRGGBB.
public struct PaletteColors: Hashable, Sendable {
    public var background: Int
    public var ink: Int
    public var accent: Int

    public init(_ background: Int, _ ink: Int, _ accent: Int) {
        self.background = background
        self.ink = ink
        self.accent = accent
    }

    /// La couleur « ton sur ton » des styles plein cadre : le fond, légèrement tiré vers le texte.
    public var texture: Int { PaletteColors.mix(background, ink, 0.16) }

    /// Mélange linéaire de deux couleurs 0xRRGGBB (t = 0 : a, t = 1 : b).
    public static func mix(_ a: Int, _ b: Int, _ t: Double) -> Int {
        func c(_ v: Int, _ shift: Int) -> Double { Double((v >> shift) & 0xFF) }
        func m(_ shift: Int) -> Int { Int((c(a, shift) + (c(b, shift) - c(a, shift)) * t).rounded()) }
        return (m(16) << 16) | (m(8) << 8) | m(0)
    }

    public init(_ custom: CustomColors) {
        self.init(custom.background, custom.ink, custom.accent)
    }
}

/// Une palette : sa version claire et sa version sombre.
public struct HoraPalette: Identifiable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var light: PaletteColors
    public var dark: PaletteColors

    public func colors(dark isDark: Bool) -> PaletteColors { isDark ? dark : light }
}

/// La bibliothèque de palettes. Toutes sont disponibles pour tous les styles ; chaque style
/// a la sienne par défaut.
public enum PaletteLibrary {
    /// Identifiant réservé aux couleurs libres.
    public static let customID = "custom"

    public static let all: [HoraPalette] = [
        HoraPalette(id: "vermillon", name: "Vermillon",
                    light: .init(0xC4361A, 0xF6EEE3, 0x1A1210), dark: .init(0x15110F, 0xE9502E, 0xF6EEE3)),
        HoraPalette(id: "signal", name: "Signal",
                    light: .init(0xF0B323, 0x141414, 0x7A1F0E), dark: .init(0x141414, 0xF0B323, 0xF6EEE3)),
        HoraPalette(id: "sauge", name: "Sauge",
                    light: .init(0xC9D4BC, 0x17211A, 0xB2452A), dark: .init(0x17211A, 0xC9D4BC, 0xE7A07F)),
        HoraPalette(id: "outremer", name: "Outremer",
                    light: .init(0x2340B8, 0xF2EFE6, 0xF0B323), dark: .init(0x0B1233, 0x9AABFF, 0xF2EFE6)),
        HoraPalette(id: "lagune", name: "Lagune",
                    light: .init(0xD7E8E2, 0x0F3B39, 0xC4572B), dark: .init(0x0F3B39, 0xD7E8E2, 0xF2A65A)),
        HoraPalette(id: "poudre", name: "Poudre",
                    light: .init(0xEBC9C4, 0x2A1B1F, 0x8E2C3A), dark: .init(0x2A1B1F, 0xEBC9C4, 0xE58A8A)),
        HoraPalette(id: "aubergine", name: "Aubergine",
                    light: .init(0xF3ECE1, 0x3A1B2A, 0x9B3B2B), dark: .init(0x2C1421, 0xEEDFCC, 0xD59B79)),
        HoraPalette(id: "nuit", name: "Nuit",
                    light: .init(0xE8ECF1, 0x0F1B2D, 0x8C6A2E), dark: .init(0x0F1B2D, 0xDCE3EC, 0xC9A86A)),
        HoraPalette(id: "ambre", name: "Ambre",
                    light: .init(0xE6E1D1, 0x2B3324, 0x8A3B12), dark: .init(0x0C0E0A, 0xE8A64A, 0xF3E3C0)),
        HoraPalette(id: "papier", name: "Papier",
                    light: .init(0xF5F2EC, 0x161412, 0x9E2A1E), dark: .init(0x0F0E0D, 0xEFEBE3, 0xD4573F)),
        HoraPalette(id: "craie", name: "Craie",
                    light: .init(0xF1F1EF, 0x111111, 0xD9381E), dark: .init(0x121212, 0xF1F1EF, 0xFF5A36)),
        HoraPalette(id: "acier", name: "Acier",
                    light: .init(0xE8E7E2, 0x1A1A18, 0xB5651D), dark: .init(0x0B0C0B, 0xD8D5CA, 0xE8A33D)),
        HoraPalette(id: "velin", name: "Vélin",
                    light: .init(0xF3EEE4, 0x2A241E, 0x8A3A2B), dark: .init(0x1A1714, 0xECE4D6, 0xC98B6B)),
        HoraPalette(id: "contraste", name: "Contraste",
                    light: .init(0xFFFFFF, 0x000000, 0xE5321E), dark: .init(0x000000, 0xFFFFFF, 0xFF5A3C)),
    ]

    public static func palette(id: String) -> HoraPalette? {
        all.first { $0.id == id }
    }

    public static func defaultID(for style: StyleID) -> String {
        switch style {
        case .manifeste: "vermillon"
        case .contour: "sauge"
        case .defonce: "signal"
        case .debord: "lagune"
        case .motamot: "craie"
        case .affiche: "vermillon"
        case .signal: "signal"
        case .large: "sauge"
        case .didone: "papier"
        case .grotesque: "craie"
        case .machine: "acier"
        case .editorial: "velin"
        }
    }

    /// Les couleurs effectives d'un compteur.
    ///
    /// Ordre de priorité : couleurs libres, puis palette choisie (ou surcharge du widget),
    /// puis palette du style. Le ton choisit la version claire ou sombre d'une palette ;
    /// les couleurs libres ne dépendent pas du ton.
    public static func resolve(style: StyleID, paletteID: String?, custom: CustomColors?, dark: Bool) -> PaletteColors {
        if paletteID == customID || (paletteID == nil && custom != nil), let custom {
            return PaletteColors(custom)
        }
        let palette = paletteID.flatMap(palette(id:)) ?? palette(id: defaultID(for: style)) ?? all[0]
        return palette.colors(dark: dark)
    }
}
