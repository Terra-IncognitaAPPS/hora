import Foundation

/// Découpages de texte pour les styles plein cadre.
public enum TextLayout {
    /// Une devise en lignes : un mot par ligne, au plus `maxLines` (les mots voisins les plus
    /// courts se regroupent). Un mot seul et long se coupe en tranches, comme sur une affiche :
    /// « Amsterdam » → AMS / TER / DAM.
    public static func lines(_ text: String, maxLines: Int = 4) -> [String] {
        var words = text.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty else { return [] }
        if words.count == 1, let word = words.first, word.count > 5, maxLines > 2 {
            let slices = min(3, Int((Double(word.count) / 4).rounded(.up)))
            let size = Int((Double(word.count) / Double(slices)).rounded(.up))
            let chars = Array(word)
            return stride(from: 0, to: chars.count, by: size).map { String(chars[$0..<min($0 + size, chars.count)]) }
        }
        while words.count > max(1, maxLines) {
            var best = 0
            var bestLength = Int.max
            for i in 0..<(words.count - 1) where words[i].count + words[i + 1].count < bestLength {
                best = i
                bestLength = words[i].count + words[i + 1].count
            }
            words.replaceSubrange(best...(best + 1), with: [words[best] + " " + words[best + 1]])
        }
        return words
    }

    /// Un nombre en toutes lettres (orthographe traditionnelle en français).
    public static func spelled(_ n: Int, _ lang: FaceLanguage = .current) -> String {
        lang == .fr ? french(n) : english(n)
    }

    // MARK: Français

    private static let units = ["zéro", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix",
                                "onze", "douze", "treize", "quatorze", "quinze", "seize", "dix-sept", "dix-huit", "dix-neuf"]
    private static let tens = [2: "vingt", 3: "trente", 4: "quarante", 5: "cinquante", 6: "soixante"]

    private static func under100(_ n: Int) -> String {
        if n < 20 { return units[n] }
        let t = n / 10, u = n % 10
        switch t {
        case 2...6:
            let base = tens[t]!
            return u == 0 ? base : u == 1 ? "\(base) et un" : "\(base)-\(units[u])"
        case 7:
            return u == 1 ? "soixante et onze" : "soixante-\(units[10 + u])"
        case 8:
            return u == 0 ? "quatre-vingts" : "quatre-vingt-\(units[u])"
        default:
            return "quatre-vingt-\(units[10 + u])"
        }
    }

    private static func under1000(_ n: Int) -> String {
        let h = n / 100, r = n % 100
        if h == 0 { return under100(r) }
        let hundreds = h == 1 ? "cent" : "\(units[h]) cent"
        if r == 0 { return h > 1 ? hundreds + "s" : hundreds }
        return "\(hundreds) \(under100(r))"
    }

    static func french(_ n: Int) -> String {
        guard n >= 0 else { return "moins \(french(-n))" }
        if n < 1000 { return under1000(n) }
        if n >= 1_000_000 { return "\(n)" }
        let m = n / 1000, r = n % 1000
        var thousands = m == 1 ? "mille" : "\(under1000(m)) mille"
        if thousands.hasSuffix("cents mille") { thousands = thousands.replacingOccurrences(of: "cents mille", with: "cent mille") }
        thousands = thousands.replacingOccurrences(of: "quatre-vingts mille", with: "quatre-vingt mille")
        return r == 0 ? thousands : "\(thousands) \(under1000(r))"
    }

    // MARK: Anglais

    private static let enUnits = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
                                  "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
    private static let enTens = ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]

    static func english(_ n: Int) -> String {
        guard n >= 0 else { return "minus \(english(-n))" }
        if n < 20 { return enUnits[n] }
        if n < 100 { return n % 10 == 0 ? enTens[n / 10] : "\(enTens[n / 10])-\(enUnits[n % 10])" }
        if n < 1000 { return n % 100 == 0 ? "\(enUnits[n / 100]) hundred" : "\(enUnits[n / 100]) hundred \(english(n % 100))" }
        if n < 1_000_000 { return n % 1000 == 0 ? "\(english(n / 1000)) thousand" : "\(english(n / 1000)) thousand \(english(n % 1000))" }
        return "\(n)"
    }
}
