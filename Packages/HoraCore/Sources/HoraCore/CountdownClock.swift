import Foundation

/// Lecture d'un compteur à un instant donné.
public struct ClockReading: Equatable, Sendable {
    /// Secondes entières restantes (à rebours) ou écoulées (depuis), jamais négatives.
    public var totalSeconds: Int
    public var days: Int
    public var hours: Int
    public var minutes: Int
    public var seconds: Int
    /// Vrai pour un compte à rebours dont la date est atteinte.
    public var hasArrived: Bool
    /// Le sens effectif : un compteur « Depuis » dont la date est future compte d'abord à rebours.
    public var effectiveDirection: Direction

    public var weeks: Int { days / 7 }
    public var daysAfterWeeks: Int { days % 7 }
}

/// Le calcul du temps d'Hora.
///
/// Décision (journal, 2026-12-01) : les jours sont des blocs de 24 h (86 400 s) mesurés sur
/// l'instant absolu. Le compte reste donc continu au passage à l'heure d'été.
public enum CountdownClock {
    public static let day: TimeInterval = 86_400
    public static let hour: TimeInterval = 3_600

    public static func effectiveDirection(_ direction: Direction, target: Date, at now: Date) -> Direction {
        // Un compteur « Depuis » réglé sur une date future attend son départ en comptant à rebours.
        direction == .since && now < target ? .until : direction
    }

    public static func reading(target: Date, direction: Direction, at now: Date) -> ClockReading {
        let dir = effectiveDirection(direction, target: target, at: now)
        let raw = dir == .until ? target.timeIntervalSince(now) : now.timeIntervalSince(target)
        // À rebours, on arrondit au supérieur : il reste 0:00:01 jusqu'à l'instant exact.
        let total = max(0, dir == .until ? Int(raw.rounded(.up)) : Int(raw.rounded(.down)))
        let d = total / 86_400
        let h = (total % 86_400) / 3_600
        let m = (total % 3_600) / 60
        let s = total % 60
        return ClockReading(totalSeconds: total, days: d, hours: h, minutes: m, seconds: s,
                            hasArrived: direction == .until && now >= target, effectiveDirection: dir)
    }

    public static func reading(_ snapshot: CountdownSnapshot, at now: Date) -> ClockReading {
        reading(target: snapshot.target, direction: snapshot.direction, at: now)
    }

    /// Le bloc de 24 h en cours et l'intervalle à confier au texte minuterie du système.
    public struct DayBlock: Equatable, Sendable {
        /// Jours entiers affichés pendant tout le bloc.
        public var days: Int
        /// Intervalle pour `Text(timerInterval:countsDown:)`, toujours inférieur ou égal à 24 h.
        public var timerInterval: ClosedRange<Date>
        public var countsDown: Bool
        /// Fin du bloc : la prochaine entrée de chronologie.
        public var end: Date
    }

    /// - Returns: `nil` quand le compte à rebours est arrivé (état final).
    public static func dayBlock(target: Date, direction: Direction, at now: Date) -> DayBlock? {
        let dir = effectiveDirection(direction, target: target, at: now)
        switch dir {
        case .until:
            let remaining = target.timeIntervalSince(now)
            guard remaining > 0 else { return nil }
            // Nombre de blocs entiers qui restent après celui en cours.
            let days = Int((remaining / day).rounded(.down))
            let blockEnd = target.addingTimeInterval(-Double(days) * day)
            // Cas limite : pile sur une frontière, le bloc commence maintenant.
            let end = blockEnd <= now ? blockEnd.addingTimeInterval(day) : blockEnd
            let d = blockEnd <= now ? days - 1 : days
            let start = end.addingTimeInterval(-day)
            return DayBlock(days: d, timerInterval: start...end, countsDown: true, end: end)
        case .since:
            let elapsed = max(0, now.timeIntervalSince(target))
            let days = Int((elapsed / day).rounded(.down))
            let start = target.addingTimeInterval(Double(days) * day)
            let end = start.addingTimeInterval(day)
            return DayBlock(days: days, timerInterval: start...end, countsDown: false, end: end)
        }
    }

    /// Les dates auxquelles l'affichage d'un widget change, à partir de `now`.
    ///
    /// - Précision complète, jours seuls, semaines : une date par changement de jour.
    /// - Jours et heures : une date par changement d'heure.
    /// - Un compte à rebours ajoute la date cible (état final) et s'arrête là.
    /// - Le résultat commence toujours par `now` et compte au plus `limit` dates.
    public static func timelineDates(target: Date, direction: Direction, precision: Precision,
                                     from now: Date, limit: Int = 48) -> [Date] {
        var dates = [now]
        let step = precision == .daysHours ? hour : day
        var cursor = now
        while dates.count < limit {
            let dir = effectiveDirection(direction, target: target, at: cursor)
            let next: Date
            switch dir {
            case .until:
                let remaining = target.timeIntervalSince(cursor)
                if remaining <= 0 { return dates }
                let k = (remaining / step).rounded(.down)
                var candidate = target.addingTimeInterval(-k * step)
                if candidate <= cursor { candidate = candidate.addingTimeInterval(step) }
                next = candidate
            case .since:
                let elapsed = cursor.timeIntervalSince(target)
                let k = (elapsed / step).rounded(.down) + 1
                next = target.addingTimeInterval(k * step)
            }
            dates.append(next)
            cursor = next
            if direction == .until && next >= target { break }
        }
        return dates
    }
}
