import AppIntents
import HoraCore
import SwiftUI
import WidgetKit

@main
struct HoraWidgetBundle: WidgetBundle {
    init() {
        HoraFonts.registerAll()
    }

    var body: some Widget {
        CountdownWidget()
    }
}

/// Le widget Hora : écran d'accueil (iPhone, Mac), StandBy, écran verrouillé (iPhone).
struct CountdownWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: HoraIdentifiers.widgetKind,
                               intent: ConfigureCountdownIntent.self,
                               provider: CountdownProvider()) { entry in
            CountdownWidgetView(entry: entry)
        }
        .configurationDisplayName("Hora")
        .description("Une devise, un compte à rebours.")
        .supportedFamilies(Self.families)
    }

    static var families: [WidgetFamily] {
        #if os(macOS)
        [.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge]
        #else
        [.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryCircular, .accessoryInline]
        #endif
    }
}

// MARK: - Chronologie

struct CountdownEntry: TimelineEntry {
    let date: Date
    let snapshot: CountdownSnapshot?
    var style: StyleID? = nil
    var tone: Tone? = nil
}

struct CountdownProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CountdownEntry {
        CountdownEntry(date: Date(), snapshot: .sample())
    }

    func snapshot(for configuration: ConfigureCountdownIntent, in context: Context) async -> CountdownEntry {
        let now = Date()
        // Dans la galerie de widgets, sans compteur encore : l'exemple « Every Second Counts ».
        let snapshot = resolve(configuration) ?? (context.isPreview ? .sample(now: now) : nil)
        return CountdownEntry(date: now, snapshot: snapshot,
                              style: configuration.style.style, tone: configuration.tone.tone)
    }

    func timeline(for configuration: ConfigureCountdownIntent, in context: Context) async -> Timeline<CountdownEntry> {
        let now = Date()
        guard let snapshot = resolve(configuration) else {
            // Pas encore de compteur : l'app rechargera les widgets à la première création.
            return Timeline(entries: [CountdownEntry(date: now, snapshot: nil)], policy: .never)
        }
        // Une entrée par changement de jour (ou d'heure en précision « jours et heures ») ;
        // les secondes défilent seules grâce au texte minuterie du système.
        let dates = CountdownClock.timelineDates(target: snapshot.target, direction: snapshot.direction,
                                                 precision: snapshot.precision, from: now, limit: 40)
        let entries = dates.map {
            CountdownEntry(date: $0, snapshot: snapshot,
                           style: configuration.style.style, tone: configuration.tone.tone)
        }
        let arrives = snapshot.direction == .until && dates.last.map { $0 >= snapshot.target } == true
        return Timeline(entries: entries, policy: arrives ? .never : .atEnd)
    }

    func recommendations() -> [AppIntentRecommendation<ConfigureCountdownIntent>] {
        // Configurations toutes prêtes, là où le système en propose (sans passer par l'appui long).
        SnapshotStore.shared.load().prefix(8).map { snapshot in
            AppIntentRecommendation(intent: ConfigureCountdownIntent(countdown: CountdownEntity(snapshot)),
                                    description: "\(snapshot.motto.isEmpty ? "Compteur" : snapshot.motto)")
        }
    }

    private func resolve(_ configuration: ConfigureCountdownIntent) -> CountdownSnapshot? {
        let store = SnapshotStore.shared
        if let id = configuration.countdown?.id {
            // Un compteur supprimé : on retombe sur le compteur par défaut plutôt qu'un widget vide.
            return store.countdown(id: id) ?? store.defaultCountdown()
        }
        return store.defaultCountdown()
    }
}

// MARK: - Vue

struct CountdownWidgetView: View {
    let entry: CountdownEntry

    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if let snapshot = entry.snapshot {
            let style = entry.style ?? snapshot.style
            let tone = entry.tone ?? snapshot.tone
            let content = FaceContentBuilder.make(snapshot, at: entry.date, rendering: .widgetLive, style: style)
            let colors = renderingMode == .fullColor
                ? StylePalette.colors(style: style, tone: tone, scheme: colorScheme, accent: snapshot.accent)
                : FaceColors.systemTinted
            CountdownFace(content: content, family: FaceFamily(family), colors: colors, inWidget: true)
                .containerBackground(colors.background, for: .widget)
                .widgetURL(URL(string: "hora://clock/\(snapshot.id.uuidString)"))
        } else {
            let colors = StylePalette.colors(style: .editorial, tone: .system, scheme: colorScheme, accent: false)
            Text("Crée un compteur dans Hora.")
                .font(StyleBook.Editorial.motto.font(13))
                .multilineTextAlignment(.center)
                .foregroundStyle(renderingMode == .fullColor ? colors.ink : .primary)
                .containerBackground(renderingMode == .fullColor ? colors.background : .clear, for: .widget)
        }
    }
}
