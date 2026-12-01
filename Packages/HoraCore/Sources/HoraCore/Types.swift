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

/// Les quatre styles typographiques.
public enum StyleID: String, Codable, CaseIterable, Sendable, Identifiable {
    case didone
    case grotesque
    case machine
    case editorial

    public var id: String { rawValue }
}

/// Ton : clair, sombre ou celui du système.
public enum Tone: String, Codable, CaseIterable, Sendable, Identifiable {
    case light
    case dark
    case system

    public var id: String { rawValue }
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

    public init(id: UUID = UUID(), motto: String, target: Date, timeZoneID: String = TimeZone.current.identifier,
                direction: Direction = .until, precision: Precision = .full, style: StyleID = .didone,
                tone: Tone = .system, accent: Bool = false, sortIndex: Double = 0) {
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
