import AppIntents
import Foundation
import HoraCore

/// Un compteur tel que le voient les widgets, Siri et Raccourcis. Lu dans l'instantané du groupe d'app.
struct CountdownEntity: AppEntity, Identifiable {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Compteur"
    static let defaultQuery = CountdownQuery()

    var id: UUID
    var motto: String
    var target: Date

    init(_ snapshot: CountdownSnapshot) {
        id = snapshot.id
        motto = snapshot.motto
        target = snapshot.target
    }

    var title: String { motto.isEmpty ? "Sans devise" : motto }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)",
                              subtitle: "\(target.formatted(date: .long, time: .shortened))")
    }
}

struct CountdownQuery: EntityStringQuery {
    func entities(for identifiers: [UUID]) async throws -> [CountdownEntity] {
        let all = SnapshotStore.shared.load()
        return identifiers.compactMap { id in all.first { $0.id == id }.map(CountdownEntity.init) }
    }

    func suggestedEntities() async throws -> [CountdownEntity] {
        SnapshotStore.shared.load().map(CountdownEntity.init)
    }

    func entities(matching string: String) async throws -> [CountdownEntity] {
        let needle = string.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        return SnapshotStore.shared.load()
            .filter { $0.motto.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil).contains(needle) }
            .map(CountdownEntity.init)
    }

    func defaultResult() async -> CountdownEntity? {
        SnapshotStore.shared.defaultCountdown().map(CountdownEntity.init)
    }
}

/// Style d'un widget : celui du compteur, ou une surcharge.
enum StyleChoice: String, AppEnum {
    case countdown, manifeste, contour, defonce, debord, motamot, affiche, signal, large, didone, grotesque, machine, editorial

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Style"
    static let caseDisplayRepresentations: [StyleChoice: DisplayRepresentation] = [
        .countdown: "Celui du compteur",
        .manifeste: "Manifeste",
        .contour: "Contour",
        .defonce: "Défonce",
        .debord: "Débord",
        .motamot: "Mot à mot",
        .affiche: "Affiche",
        .signal: "Signalétique",
        .large: "Large",
        .didone: "Didone",
        .grotesque: "Grotesque",
        .machine: "Machine",
        .editorial: "Éditorial",
    ]

    var style: StyleID? { StyleID(rawValue: rawValue) }
}

/// Ton d'un widget : celui du compteur, ou une surcharge.
enum ToneChoice: String, AppEnum {
    case countdown, light, dark, system

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Ton"
    static let caseDisplayRepresentations: [ToneChoice: DisplayRepresentation] = [
        .countdown: "Celui du compteur",
        .light: "Clair",
        .dark: "Sombre",
        .system: "Système",
    ]

    var tone: Tone? { Tone(rawValue: rawValue) }
}

/// Palette d'un widget : celle du compteur, ou une palette de la bibliothèque.
/// Les identifiants reprennent ceux de `PaletteLibrary`.
enum PaletteChoice: String, AppEnum {
    case countdown, vermillon, signal, sauge, outremer, lagune, poudre, aubergine, nuit, ambre
    case papier, craie, acier, velin, contraste

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Couleurs"
    static let caseDisplayRepresentations: [PaletteChoice: DisplayRepresentation] = [
        .countdown: "Celles du compteur",
        .vermillon: "Vermillon",
        .signal: "Signal",
        .sauge: "Sauge",
        .outremer: "Outremer",
        .lagune: "Lagune",
        .poudre: "Poudre",
        .aubergine: "Aubergine",
        .nuit: "Nuit",
        .ambre: "Ambre",
        .papier: "Papier",
        .craie: "Craie",
        .acier: "Acier",
        .velin: "Vélin",
        .contraste: "Contraste",
    ]

    var paletteID: String? { self == .countdown ? nil : rawValue }
}

/// Configuration d'un widget par appui long : le compteur, son style et son ton.
struct ConfigureCountdownIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Compteur"
    static let description = IntentDescription("Choisis le compteur affiché, et au besoin un autre style, d'autres couleurs ou un autre ton.")

    @Parameter(title: "Compteur")
    var countdown: CountdownEntity?

    @Parameter(title: "Style", default: .countdown)
    var style: StyleChoice

    @Parameter(title: "Couleurs", default: .countdown)
    var palette: PaletteChoice

    @Parameter(title: "Ton", default: .countdown)
    var tone: ToneChoice

    init() {}

    init(countdown: CountdownEntity?, style: StyleChoice = .countdown, palette: PaletteChoice = .countdown,
         tone: ToneChoice = .countdown) {
        self.countdown = countdown
        self.style = style
        self.palette = palette
        self.tone = tone
    }
}
