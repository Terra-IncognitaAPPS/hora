import Foundation

/// Langue des libellés des faces : français par défaut, anglais si l'appareil est en anglais.
public enum FaceLanguage: String, Sendable {
    case fr, en

    public static var current: FaceLanguage {
        let code = Locale.preferredLanguages.first.map { String($0.prefix(2)) } ?? "fr"
        return code == "en" ? .en : .fr
    }
}

/// Mise en forme des nombres et libellés d'Hora.
public enum HoraFormat {
    static let thin = "\u{2009}"          // espace fine
    static let nnbsp = "\u{202F}"         // espace fine insécable
    public static let minus = "\u{2212}"  // signe moins typographique

    /// Format de l'app (décidé) : `04 : 12 : 57`, heure sur deux chiffres, espaces fines.
    public static func appTimer(_ r: ClockReading) -> String {
        [r.hours, r.minutes, r.seconds].map(pad2).joined(separator: "\(thin):\(thin)")
    }

    /// Format imposé par le système dans les widgets : `4:12:57`, ou `12:57` sous une heure.
    /// Sert aux aperçus d'atelier, pour montrer exactement ce que le widget affichera.
    public static func widgetTimer(_ r: ClockReading) -> String {
        r.hours > 0 ? "\(r.hours):\(pad2(r.minutes)):\(pad2(r.seconds))" : "\(r.minutes):\(pad2(r.seconds))"
    }

    /// Précision « jours et heures » : `04 h`.
    public static func hoursOnly(_ r: ClockReading, _ lang: FaceLanguage = .current) -> String {
        lang == .fr ? "\(pad2(r.hours))\(nnbsp)h" : "\(pad2(r.hours))\(nnbsp)h"
    }

    public static func pad2(_ n: Int) -> String { n < 10 ? "0\(n)" : "\(n)" }

    public static func dayUnit(_ n: Int, _ lang: FaceLanguage = .current) -> String {
        switch lang {
        case .fr: return n > 1 ? "jours" : "jour"
        case .en: return n == 1 ? "day" : "days"
        }
    }

    public static func weekUnit(_ n: Int, _ lang: FaceLanguage = .current) -> String {
        switch lang {
        case .fr: return n > 1 ? "semaines" : "semaine"
        case .en: return n == 1 ? "week" : "weeks"
        }
    }

    /// « et 3 jours » sous un nombre de semaines.
    public static func andDays(_ n: Int, _ lang: FaceLanguage = .current) -> String {
        switch lang {
        case .fr: return "et \(n)\(nnbsp)\(dayUnit(n, lang))"
        case .en: return "and \(n) \(dayUnit(n, lang))"
        }
    }

    /// Le compte du style Machine : `J−127`, `J+43` (français), `T−127`, `T+43` (anglais).
    public static func machineCount(_ value: Int, direction: Direction, _ lang: FaceLanguage = .current) -> String {
        let letter = lang == .fr ? "J" : "T"
        return "\(letter)\(direction == .until ? minus : "+")\(value)"
    }

    /// La lettre seule, à l'arrivée : le jour J.
    public static func machineArrival(_ lang: FaceLanguage = .current) -> String { lang == .fr ? "J" : "T" }

    /// Phrase de l'état final, propre au style.
    public static func arrival(_ style: StyleID, _ lang: FaceLanguage = .current) -> String {
        switch (style, lang) {
        case (.manifeste, .fr): return "Maintenant"
        case (.manifeste, .en): return "Now"
        case (.contour, .fr): return "maintenant."
        case (.contour, .en): return "now."
        case (.defonce, .fr): return "Arrivé"
        case (.defonce, .en): return "Arrived"
        case (.debord, _): return machineArrival(lang)
        case (.motamot, .fr): return "c'est aujourd'hui"
        case (.motamot, .en): return "it is today"
        case (.affiche, .fr): return "Maintenant"
        case (.affiche, .en): return "Now"
        case (.signal, .fr): return "Arrivé"
        case (.signal, .en): return "Arrived"
        case (.large, .fr): return "maintenant."
        case (.large, .en): return "now."
        case (.didone, .fr): return "C'est maintenant."
        case (.didone, .en): return "It is now."
        case (.grotesque, .fr): return "Maintenant."
        case (.grotesque, .en): return "Now."
        case (.machine, _): return machineArrival(lang)
        case (.editorial, .fr): return "C'est arrivé."
        case (.editorial, .en): return "It has come."
        }
    }

    /// Date de passage, dans la voix du style.
    public static func arrivalDate(_ date: Date, style: StyleID, timeZone: TimeZone,
                                   withTime: Bool, _ lang: FaceLanguage = .current) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        let c = cal.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let y = c.year ?? 0, mo = c.month ?? 1, d = c.day ?? 1, h = c.hour ?? 0, mi = c.minute ?? 0
        let month = monthName(mo, lang)
        switch style {
        case .didone, .affiche, .signal, .large, .manifeste, .contour, .defonce, .debord, .motamot:
            let base = lang == .fr ? "\(d) \(month) \(y)" : "\(month) \(d), \(y)"
            return withTime ? "\(base) · \(pad2(h)):\(pad2(mi))" : base
        case .grotesque:
            let base = "\(pad2(d)).\(pad2(mo)).\(y)"
            return withTime ? "\(base) \(pad2(h)):\(pad2(mi))" : base
        case .machine:
            return "\(y)-\(pad2(mo))-\(pad2(d))" + (withTime ? " \(pad2(h)):\(pad2(mi))" : "")
        case .editorial:
            if lang == .fr {
                return "le \(d) \(month) \(y)" + (withTime ? ", à \(h)\(nnbsp)h\(nnbsp)\(pad2(mi))" : "")
            }
            return "\(month) \(d), \(y)" + (withTime ? ", at \(h):\(pad2(mi))" : "")
        }
    }

    public static func monthName(_ month: Int, _ lang: FaceLanguage = .current) -> String {
        let fr = ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août",
                  "septembre", "octobre", "novembre", "décembre"]
        let en = ["January", "February", "March", "April", "May", "June", "July", "August",
                  "September", "October", "November", "December"]
        let i = min(max(month, 1), 12) - 1
        return lang == .fr ? fr[i] : en[i]
    }

    /// Phrase du widget en ligne et des réponses de Siri : « 127 jours, Every Second Counts ».
    public static func sentence(_ snapshot: CountdownSnapshot, at now: Date, _ lang: FaceLanguage = .current) -> String {
        let r = CountdownClock.reading(snapshot, at: now)
        let motto = snapshot.motto.trimmingCharacters(in: .whitespaces)
        if r.hasArrived {
            let when = arrivalDate(snapshot.target, style: .didone, timeZone: snapshot.timeZone, withTime: false, lang)
            return motto.isEmpty ? when : "\(motto), \(when)"
        }
        let count = "\(r.days)\(lang == .fr ? nnbsp : " ")\(dayUnit(r.days, lang))"
        return motto.isEmpty ? count : "\(count), \(motto)"
    }

    /// Réponse parlée de Siri : « Il reste 127 jours avant Amsterdam. »
    public static func spoken(_ snapshot: CountdownSnapshot, at now: Date, _ lang: FaceLanguage = .current) -> String {
        let r = CountdownClock.reading(snapshot, at: now)
        let name = snapshot.motto.isEmpty ? (lang == .fr ? "la date" : "the date") : snapshot.motto
        let days = "\(r.days) \(dayUnit(r.days, lang))"
        if r.hasArrived {
            let when = arrivalDate(snapshot.target, style: .didone, timeZone: snapshot.timeZone, withTime: false, lang)
            return lang == .fr ? "\(name) : c'est arrivé, le \(when)." : "\(name): it came on \(when)."
        }
        switch (r.effectiveDirection, lang) {
        case (.until, .fr):
            return r.days == 0 ? "\(name), c'est aujourd'hui, dans \(r.hours) h \(r.minutes) min." : "Il reste \(days) avant \(name)."
        case (.until, .en):
            return r.days == 0 ? "\(name) is today, in \(r.hours) h \(r.minutes) min." : "\(days) to go until \(name)."
        case (.since, .fr):
            return "\(days) depuis \(name)."
        case (.since, .en):
            return "\(days) since \(name)."
        }
    }
}
