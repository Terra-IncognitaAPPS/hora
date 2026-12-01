import Foundation

/// Comment la ligne secondaire (heures, minutes, secondes) est produite.
public enum TimerRendering: Sendable, Equatable {
    /// Dans l'app : `04 : 12 : 57`, redessiné chaque seconde par l'app.
    case app
    /// Aperçu fidèle au widget (atelier) : `4:12:57`, redessiné par l'app.
    case widgetPreview
    /// Dans un widget : texte minuterie du système, qui défile seul.
    case widgetLive
}

/// Ligne secondaire d'une face.
public enum SecondaryLine: Sendable, Equatable {
    case none
    case text(String)
    /// Texte minuterie du système (`Text(timerInterval:countsDown:)`).
    case liveTimer(ClosedRange<Date>, countsDown: Bool)
}

/// Ce qu'une face affiche, indépendamment de sa mise en page.
public struct FaceContent: Sendable, Equatable {
    public enum State: Sendable, Equatable {
        case running
        case arrived(Date)
    }

    public var style: StyleID
    public var motto: String
    /// Le grand nombre : `127`, ou `J−127` pour Machine.
    public var primary: String
    /// L'unité sous ou à côté du nombre : `jours`, `semaines`. Vide pour Machine.
    public var unit: String
    public var secondary: SecondaryLine
    public var state: State
    /// Phrase et date de l'état final.
    public var arrivalPhrase: String
    public var arrivalDate: String
    public var arrivalDateWithTime: String
    /// Nombre de jours (widgets circulaire et en ligne).
    public var days: Int
    public var sentence: String

    public var hasArrived: Bool { if case .arrived = state { return true } else { return false } }
}

public enum FaceContentBuilder {
    /// Construit le contenu d'une face pour un compteur à un instant donné.
    ///
    /// - Parameter style: surcharge du style (configuration d'un widget).
    public static func make(_ snapshot: CountdownSnapshot, at now: Date, rendering: TimerRendering,
                            style: StyleID? = nil, language lang: FaceLanguage = .current) -> FaceContent {
        let style = style ?? snapshot.style
        let r = CountdownClock.reading(snapshot, at: now)
        let tz = snapshot.timeZone

        var primary = "\(r.days)"
        var unit = HoraFormat.dayUnit(r.days, lang)
        var secondary = SecondaryLine.none

        switch snapshot.precision {
        case .days:
            break
        case .weeksDays:
            primary = "\(r.weeks)"
            unit = HoraFormat.weekUnit(r.weeks, lang)
            secondary = .text(HoraFormat.andDays(r.daysAfterWeeks, lang))
        case .daysHours:
            secondary = .text(HoraFormat.hoursOnly(r, lang))
        case .full:
            switch rendering {
            case .app:
                secondary = .text(HoraFormat.appTimer(r))
            case .widgetPreview:
                secondary = .text(HoraFormat.widgetTimer(r))
            case .widgetLive:
                if let block = CountdownClock.dayBlock(target: snapshot.target, direction: snapshot.direction, at: now) {
                    secondary = .liveTimer(block.timerInterval, countsDown: block.countsDown)
                    primary = "\(block.days)"
                    unit = HoraFormat.dayUnit(block.days, lang)
                }
            }
        }

        if style == .motamot {
            // Le compte en toutes lettres : « cent vingt-sept jours ».
            let value = snapshot.precision == .weeksDays ? r.weeks : (Int(primary) ?? r.days)
            primary = "\(TextLayout.spelled(value, lang)) \(unit)"
            unit = ""
        }

        if style == .machine {
            let value = snapshot.precision == .weeksDays ? r.weeks : (Int(primary) ?? r.days)
            primary = HoraFormat.machineCount(value, direction: r.effectiveDirection, lang)
            unit = snapshot.precision == .weeksDays ? HoraFormat.weekUnit(r.weeks, lang) : ""
        }

        return FaceContent(
            style: style,
            motto: snapshot.motto,
            primary: primary,
            unit: unit,
            secondary: secondary,
            state: r.hasArrived ? .arrived(snapshot.target) : .running,
            arrivalPhrase: HoraFormat.arrival(style, lang),
            arrivalDate: HoraFormat.arrivalDate(snapshot.target, style: style, timeZone: tz, withTime: false, lang),
            arrivalDateWithTime: HoraFormat.arrivalDate(snapshot.target, style: style, timeZone: tz, withTime: true, lang),
            days: r.days,
            sentence: HoraFormat.sentence(snapshot, at: now, lang)
        )
    }
}
