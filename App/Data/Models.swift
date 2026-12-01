import Foundation
import HoraCore
import SwiftData

// Contraintes de CloudKit : toutes les propriétés ont une valeur par défaut ou sont optionnelles,
// aucun attribut unique, et les énumérations sont stockées en texte brut.

@Model
final class Countdown {
    var id: UUID = UUID()
    var motto: String = ""
    var targetDate: Date = Date()
    var timeZoneID: String = TimeZone.current.identifier
    var directionRaw: String = Direction.until.rawValue
    var precisionRaw: String = Precision.full.rawValue
    var styleRaw: String = StyleID.didone.rawValue
    var toneRaw: String = Tone.system.rawValue
    var accentOn: Bool = false
    var sortIndex: Double = 0
    var createdAt: Date = Date()
    /// Identifiant de l'événement de calendrier d'origine (lecture seule, sans lien vivant).
    var calendarEventID: String?
    /// Palette choisie (`nil` = celle du style, "custom" = couleurs libres).
    var paletteID: String?
    /// Couleurs libres, en 0xRRGGBB.
    var customBackground: Int?
    var customInk: Int?
    var customAccent: Int?

    init(motto: String = "", targetDate: Date, timeZoneID: String = TimeZone.current.identifier,
         direction: Direction = .until, precision: Precision = .full, style: StyleID = .didone,
         tone: Tone = .system, accentOn: Bool = false, sortIndex: Double = 0) {
        self.id = UUID()
        self.motto = motto
        self.targetDate = targetDate
        self.timeZoneID = timeZoneID
        self.directionRaw = direction.rawValue
        self.precisionRaw = precision.rawValue
        self.styleRaw = style.rawValue
        self.toneRaw = tone.rawValue
        self.accentOn = accentOn
        self.sortIndex = sortIndex
        self.createdAt = Date()
    }

    var direction: Direction {
        get { Direction(rawValue: directionRaw) ?? .until }
        set { directionRaw = newValue.rawValue }
    }

    var precision: Precision {
        get { Precision(rawValue: precisionRaw) ?? .full }
        set { precisionRaw = newValue.rawValue }
    }

    var style: StyleID {
        get { StyleID(rawValue: styleRaw) ?? .didone }
        set { styleRaw = newValue.rawValue }
    }

    var tone: Tone {
        get { Tone(rawValue: toneRaw) ?? .system }
        set { toneRaw = newValue.rawValue }
    }

    var timeZone: TimeZone {
        get { TimeZone(identifier: timeZoneID) ?? .current }
        set { timeZoneID = newValue.identifier }
    }

    var customColors: CustomColors? {
        get {
            guard let customBackground, let customInk else { return nil }
            return CustomColors(background: customBackground, ink: customInk, accent: customAccent ?? customInk)
        }
        set {
            customBackground = newValue?.background
            customInk = newValue?.ink
            customAccent = newValue?.accent
        }
    }

    var snapshot: CountdownSnapshot {
        CountdownSnapshot(id: id, motto: motto, target: targetDate, timeZoneID: timeZoneID,
                          direction: direction, precision: precision, style: style, tone: tone,
                          accent: accentOn, sortIndex: sortIndex,
                          paletteID: paletteID, customColors: customColors)
    }

    func hasArrived(at now: Date = Date()) -> Bool {
        direction == .until && now >= targetDate
    }
}

/// Bibliothèque de devises, modifiable.
@Model
final class Motto {
    var text: String = ""
    var language: String = "en"
    var sortIndex: Double = 0
    var isBuiltIn: Bool = false

    init(text: String, language: String, sortIndex: Double, isBuiltIn: Bool = false) {
        self.text = text
        self.language = language
        self.sortIndex = sortIndex
        self.isBuiltIn = isBuiltIn
    }

    static let builtIn: [(String, String)] = [
        ("Every Second Counts", "en"),
        ("Tempus fugit", "la"),
        ("Memento mori", "la"),
        ("Carpe diem", "la"),
        ("Le temps presse", "fr"),
        ("Encore", "fr"),
        ("Bientôt", "fr"),
        ("Patience", "fr"),
        ("Not long now", "en"),
        ("The day will come", "en"),
    ]
}

/// Préférences synchronisées : une seule instance (dédoublonnée au lancement).
@Model
final class Preferences {
    var defaultStyleRaw: String = StyleID.didone.rawValue
    var defaultToneRaw: String = Tone.system.rawValue
    var createdAt: Date = Date()

    init() {}

    var defaultStyle: StyleID {
        get { StyleID(rawValue: defaultStyleRaw) ?? .didone }
        set { defaultStyleRaw = newValue.rawValue }
    }

    var defaultTone: Tone {
        get { Tone(rawValue: defaultToneRaw) ?? .system }
        set { defaultToneRaw = newValue.rawValue }
    }
}
