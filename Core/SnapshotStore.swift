import Foundation

/// Identifiants partagés (décidés le 2026-12-01).
public enum HoraIdentifiers {
    public static let appGroup = "group.io.terra-incognita.hora"
    public static let cloudKitContainer = "iCloud.io.terra-incognita.hora"
    public static let widgetKind = "HoraCountdown"
    public static let accessoryKind = "HoraAccessory"
}

/// Le fichier d'instantanés du conteneur du groupe d'app.
///
/// Décision (journal) : l'app synchronise avec CloudKit et publie ici un instantané JSON de
/// tous les compteurs ; les widgets et les intentions ne lisent que ce fichier. Le widget
/// n'ouvre jamais le magasin SwiftData.
public struct SnapshotStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) { self.fileURL = fileURL }

    /// Le magasin du groupe d'app, ou un fichier temporaire si le groupe est indisponible
    /// (tests, aperçus Xcode sans signature).
    public static var shared: SnapshotStore {
        #if canImport(Darwin)
        let base = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: HoraIdentifiers.appGroup)
            ?? FileManager.default.temporaryDirectory
        #else
        let base = FileManager.default.temporaryDirectory
        #endif
        return SnapshotStore(fileURL: base.appendingPathComponent("countdowns.json"))
    }

    struct Payload: Codable {
        var version: Int
        var countdowns: [CountdownSnapshot]
    }

    public func load() -> [CountdownSnapshot] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return (try? decoder.decode(Payload.self, from: data))?.countdowns ?? []
    }

    /// Écrit l'instantané. Renvoie `false` si le contenu n'a pas changé (pas de rechargement inutile).
    @discardableResult
    public func save(_ countdowns: [CountdownSnapshot]) throws -> Bool {
        let sorted = countdowns.sorted { ($0.sortIndex, $0.target) < ($1.sortIndex, $1.target) }
        if sorted == load() { return false }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(Payload(version: 1, countdowns: sorted))
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: fileURL, options: .atomic)
        return true
    }

    public func countdown(id: UUID) -> CountdownSnapshot? {
        load().first { $0.id == id }
    }

    /// Le compteur à afficher par défaut : le prochain compte à rebours, sinon le premier.
    public func defaultCountdown(at now: Date = Date()) -> CountdownSnapshot? {
        let all = load()
        return all.filter { !$0.hasArrived(at: now) }
            .min { ($0.direction == .until ? $0.target : .distantFuture) < ($1.direction == .until ? $1.target : .distantFuture) }
            ?? all.first
    }
}
