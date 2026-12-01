import AppIntents
import HoraCore

/// « Combien de jours avant Amsterdam ? »
struct HowLongUntilIntent: AppIntent {
    static let title: LocalizedStringResource = "Combien de temps avant…"
    static let description = IntentDescription("Dit combien de jours il reste avant un compteur, ou depuis.")

    @Parameter(title: "Compteur")
    var countdown: CountdownEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Combien de temps avant \(\.$countdown)")
    }

    init() {}

    init(countdown: CountdownEntity) {
        self.countdown = countdown
    }

    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<Int> {
        guard let snapshot = SnapshotStore.shared.countdown(id: countdown.id) else {
            return .result(value: 0, dialog: "Ce compteur n'existe plus.")
        }
        let now = Date()
        let days = CountdownClock.reading(snapshot, at: now).days
        return .result(value: days, dialog: "\(HoraFormat.spoken(snapshot, at: now))")
    }
}

struct HoraShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: HowLongUntilIntent(),
            phrases: [
                "Combien de jours avant \(\.$countdown) dans \(.applicationName)",
                "Combien de temps avant \(\.$countdown) dans \(.applicationName)",
                "\(.applicationName) \(\.$countdown)",
                "How many days until \(\.$countdown) in \(.applicationName)",
            ],
            shortTitle: "Combien de jours",
            systemImageName: "hourglass"
        )
    }
}
