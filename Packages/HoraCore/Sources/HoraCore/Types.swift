import Foundation

/// Sens d'un compteur.
public enum Direction: String, Codable, CaseIterable, Sendable, Identifiable {
    /// Le temps qui reste avant la date.
    case until
    /// Le temps écoulé depuis la date. Ne finit jamais.
    case since

    public var id: String { rawValue }
}

/// Précision d'affichage.
public enum Precision: String, Codable, CaseIterable, Sendable, Identifiable {
    case days
    case daysHours
    case full
    case weeksDays

    public var id: String { rawValue }
}

/// Les styles typographiques.
public enum StyleID: String, Codable, CaseIterable, Sendable, Identifiable {
    case manifeste
    case contour
    case defonce
    case debord
    case motamot
    case affiche
    case signal
    case large
    case didone
    case grotesque
    case machine
    case editorial

    public var id: String { rawValue }

    /// Styles « plein cadre » : la devise (ou le compte en lettres) remplit tout le widget.
    public var fillsFrame: Bool {
        switch self {
        case .manifeste, .contour, .defonce, .motamot: true
        default: false
        }
    }
}

/// Ton : clair, sombre ou celui du système.
public enum Tone: String, Codable, CaseIterable, Sendable, Identifiable {
    case light
    case dark
    case system

    public var id: String { rawValue }
}

/// Couleurs libres choisies par l'utilisateur, en 0xRRGGBB.
public struct CustomColors: Codable, Hashable, Sendable {
    public var background: Int
    public var ink: Int
    public var accent: Int

    public init(background: Int, ink: Int, accent: Int) {
        self.background = background
        self.ink = ink
        self.accent = accent
    }

    /// Rapport de contraste WCAG entre le texte et le fond (1 à 21).
    public var contrast: Double { CustomColors.contrast(ink, background) }

    public static func contrast(_ a: Int, _ b: Int) -> Double {
        let la = luminance(a), lb = luminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    public static func luminance(_ hex: Int) -> Double {
        func channel(_ v: Int) -> Double {
            let c = Double(v) / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel((hex >> 16) & 0xFF) + 0.7152 * channel((hex >> 8) & 0xFF) + 0.0722 * channel(hex & 0xFF)
    }
}

/// Instantané d'un compteur : une valeur simple, sans SwiftData, que l'app écrit dans le
/// conteneur du groupe et que les widgets, les intentions et la pendule lisent.
public struct CountdownSnapshot: Codable, Hashable, Sendable, Identifiable {
    public var id: UUID
    public var motto: String
    public var target: Date
    public var timeZoneID: String
    public var direction: Direction
    public var precision: Precision
    public var style: StyleID
    public var tone: Tone
    public var accent: Bool
    public var sortIndex: Double
    /// Palette choisie ; `nil` = celle du style.
    public var paletteID: String?
    /// Couleurs libres ; prioritaires sur la palette quand elles existent.
    public var customColors: CustomColors?

    public init(id: UUID = UUID(), motto: String, target: Date, timeZoneID: String = TimeZone.current.identifier,
                direction: Direction = .until, precision: Precision = .full, style: StyleID = .didone,
                tone: Tone = .system, accent: Bool = false, sortIndex: Double = 0,
                paletteID: String? = nil, customColors: CustomColors? = nil) {
        self.id = id
        self.motto = motto
        self.target = target
        self.timeZoneID = timeZoneID
        self.direction = direction
        self.precision = precision
        self.style = style
        self.tone = tone
        self.accent = accent
        self.sortIndex = sortIndex
        self.paletteID = paletteID
        self.customColors = customColors
    }

    public var timeZone: TimeZone { TimeZone(identifier: timeZoneID) ?? .current }

    /// Un compte à rebours dont la date est passée.
    public func hasArrived(at now: Date) -> Bool {
        direction == .until && now >= target
    }

    static let sampleOffset: Int = 127 * 86_400 + 4 * 3_600 + 12 * 60 + 57

    /// Compteur d'exemple (maquettes, aperçus, widget de remplacement).
    public static func sample(now: Date = Date()) -> CountdownSnapshot {
        CountdownSnapshot(motto: "Every Second Counts",
                          target: now.addingTimeInterval(TimeInterval(sampleOffset)))
    }
}
