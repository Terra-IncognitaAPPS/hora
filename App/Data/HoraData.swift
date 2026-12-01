import Foundation
import HoraCore
import SwiftData
import WidgetKit

/// Le magasin SwiftData de l'app, synchronisé avec CloudKit (base privée).
///
/// Seule l'app ouvre ce magasin. Les widgets lisent l'instantané JSON publié par
/// `SnapshotPublisher` dans le conteneur du groupe d'app.
enum HoraData {
    static let schema = Schema([Countdown.self, Motto.self, Preferences.self])

    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let configuration: ModelConfiguration
        if inMemory {
            configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        } else {
            configuration = ModelConfiguration(schema: schema,
                                               groupContainer: .identifier(HoraIdentifiers.appGroup),
                                               cloudKitDatabase: .private(HoraIdentifiers.cloudKitContainer))
        }
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Sans iCloud (simulateur non connecté, signature absente) : magasin local.
            let local = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
            do {
                return try ModelContainer(for: schema, configurations: [local])
            } catch {
                fatalError("Impossible d'ouvrir le magasin Hora : \(error)")
            }
        }
    }

    /// Premier lancement et dédoublonnage après synchronisation.
    @MainActor
    static func prepare(_ context: ModelContext) {
        // Préférences : une seule instance, la plus ancienne gagne.
        let prefs = (try? context.fetch(FetchDescriptor<Preferences>(sortBy: [SortDescriptor(\.createdAt)]))) ?? []
        if prefs.isEmpty {
            context.insert(Preferences())
        } else {
            for extra in prefs.dropFirst() { context.delete(extra) }
        }

        // Devises : semer la bibliothèque une fois, et dédoublonner par texte.
        let mottos = (try? context.fetch(FetchDescriptor<Motto>(sortBy: [SortDescriptor(\.sortIndex)]))) ?? []
        if mottos.isEmpty && !UserDefaults.standard.bool(forKey: "hora.mottosSeeded") {
            for (index, item) in Motto.builtIn.enumerated() {
                context.insert(Motto(text: item.0, language: item.1, sortIndex: Double(index), isBuiltIn: true))
            }
            UserDefaults.standard.set(true, forKey: "hora.mottosSeeded")
        } else {
            var seen = Set<String>()
            for motto in mottos {
                let key = motto.text.lowercased()
                if seen.contains(key) { context.delete(motto) } else { seen.insert(key) }
            }
        }
        try? context.save()
    }

    @MainActor
    static func preferences(_ context: ModelContext) -> Preferences {
        if let existing = try? context.fetch(FetchDescriptor<Preferences>(sortBy: [SortDescriptor(\.createdAt)])).first {
            return existing
        }
        let created = Preferences()
        context.insert(created)
        return created
    }
}

/// Publie l'instantané des compteurs pour les widgets et recharge leurs chronologies.
enum SnapshotPublisher {
    static func publish(_ countdowns: [Countdown]) {
        publish(snapshots: countdowns.map(\.snapshot))
    }

    static func publish(snapshots: [CountdownSnapshot]) {
        do {
            if try SnapshotStore.shared.save(snapshots) {
                WidgetCenter.shared.reloadAllTimelines()
            }
        } catch {
            print("Hora : publication de l'instantané impossible : \(error)")
        }
    }
}
