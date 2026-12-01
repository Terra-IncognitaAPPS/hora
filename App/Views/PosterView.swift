import HoraCore
import ImageIO
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// L'affiche : exporter un compteur en image, au format écran de verrouillage ou carré.
struct PosterView: View {
    let countdownID: UUID

    enum Format: String, CaseIterable, Identifiable {
        case lockScreen, square
        var id: String { rawValue }
        var title: String { self == .lockScreen ? "Écran verrouillé" : "Carré" }
        /// Taille en points ; rendue à l'échelle `scale` (1290 × 2796 px et 2048 × 2048 px).
        var size: CGSize { self == .lockScreen ? CGSize(width: 430, height: 932) : CGSize(width: 1024, height: 1024) }
        var scale: CGFloat { self == .lockScreen ? 3 : 2 }
    }

    @Environment(\.dismiss) private var dismiss
    @Query private var countdowns: [Countdown]
    @State private var format: Format = .lockScreen
    @State private var dark = true
    @State private var withTimer = false
    @State private var exported: URL?

    init(countdownID: UUID) {
        self.countdownID = countdownID
        _countdowns = Query(filter: #Predicate<Countdown> { $0.id == countdownID })
    }

    var body: some View {
        VStack(spacing: 20) {
            if let countdown = countdowns.first {
                let poster = PosterCanvas(snapshot: posterSnapshot(countdown.snapshot), format: format, dark: dark, now: Date())
                poster
                    .scaleEffect(previewScale)
                    .frame(width: format.size.width * previewScale, height: format.size.height * previewScale)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: .black.opacity(0.15), radius: 12, y: 4)

                Form {
                    Picker("Format", selection: $format) {
                        ForEach(Format.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Toggle("Fond sombre", isOn: $dark)
                    Toggle("Heures, minutes et secondes", isOn: $withTimer)
                }
                .formStyle(.grouped)
                .frame(maxHeight: 200)

                if let exported {
                    ShareLink(item: exported) {
                        Label("Partager ou enregistrer l'image", systemImage: "square.and.arrow.up")
                    }
                } else {
                    Button("Préparer l'image") { exported = render(poster) }
                }
            }
        }
        .padding()
        .navigationTitle("Affiche")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } }
        }
        .onChange(of: format) { _, _ in exported = nil }
        .onChange(of: dark) { _, _ in exported = nil }
        .onChange(of: withTimer) { _, _ in exported = nil }
    }

    private var previewScale: CGFloat { format == .lockScreen ? 0.42 : 0.3 }

    /// Une image est figée : par défaut, l'affiche ne garde que les jours.
    private func posterSnapshot(_ snapshot: CountdownSnapshot) -> CountdownSnapshot {
        var s = snapshot
        if !withTimer && s.precision != .weeksDays { s.precision = .days }
        return s
    }

    @MainActor
    private func render(_ poster: PosterCanvas) -> URL? {
        let renderer = ImageRenderer(content: poster)
        renderer.scale = format.scale
        renderer.proposedSize = ProposedViewSize(format.size)
        guard let image = renderer.cgImage else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Hora-\(format.rawValue).png")
        guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
            return nil
        }
        CGImageDestinationAddImage(destination, image, nil)
        return CGImageDestinationFinalize(destination) ? url : nil
    }
}

/// La composition de l'affiche.
struct PosterCanvas: View {
    let snapshot: CountdownSnapshot
    let format: PosterView.Format
    let dark: Bool
    let now: Date

    var body: some View {
        let colors = StylePalette.colors(style: snapshot.style, dark: dark, accent: snapshot.accent)
        let content = FaceContentBuilder.make(snapshot, at: now, rendering: .app)
        ZStack {
            colors.background
            switch format {
            case .lockScreen:
                // Le tiers supérieur reste libre pour l'heure du système.
                VStack(spacing: 0) {
                    Spacer().frame(height: format.size.height * 0.36)
                    CountdownFace(content: content, family: .fill, colors: colors)
                        .frame(width: format.size.width * 0.78, height: format.size.width * 0.78)
                    Spacer()
                }
            case .square:
                CountdownFace(content: content, family: .fill, colors: colors)
                    .padding(format.size.width * 0.16)
            }
        }
        .frame(width: format.size.width, height: format.size.height)
    }
}
