import HoraCore
import SwiftData
import SwiftUI

/// La liste des compteurs : une planche d'épreuves, chaque compteur dans son propre style.
struct CountdownListView: View {
    let countdowns: [Countdown]

    @Environment(\.modelContext) private var context
    @Environment(Router.self) private var router
    #if os(macOS)
    @Environment(\.openWindow) private var openWindow
    #endif

    var body: some View {
        // Les compteurs arrivés rejoignent « Ce qui est arrivé ».
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let now = timeline.date
            let running = countdowns.filter { !$0.hasArrived(at: now) }
            ScrollView {
                if running.isEmpty {
                    EmptyBoard()
                        .padding(.top, 120)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320, maximum: 520), spacing: 20)], spacing: 20) {
                        ForEach(running) { countdown in
                            NavigationLink(value: countdown) {
                                ProofCard(snapshot: countdown.snapshot, now: now)
                            }
                            .buttonStyle(.plain)
                            .contextMenu { menu(for: countdown) }
                        }
                    }
                    .padding(16)
                }
            }
        }
    }

    @ViewBuilder
    private func menu(for countdown: Countdown) -> some View {
        Button("Pendule") { openClock(countdown.id) }
        Button("Affiche") { router.posterCountdownID = countdown.id }
        Divider()
        Button("Supprimer", role: .destructive) {
            context.delete(countdown)
            try? context.save()
        }
    }

    private func openClock(_ id: UUID) {
        #if os(macOS)
        openWindow(id: "clock", value: id)
        #else
        router.clockCountdownID = id
        #endif
    }
}

/// Une épreuve au format du widget moyen, en direct, au format de l'app (`04 : 12 : 57`).
struct ProofCard: View {
    let snapshot: CountdownSnapshot
    let now: Date
    var family: FaceFamily = .medium

    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let colors = StylePalette.colors(for: snapshot, scheme: scheme)
        let content = FaceContentBuilder.make(snapshot, at: now, rendering: .app)
        let size = family.proofSize
        CountdownFace(content: content, family: family, colors: colors)
            .padding(16)
            .environment(\.faceOuterMargins, EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
            .aspectRatio(size.width / size.height, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .background(colors.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct EmptyBoard: View {
    var body: some View {
        VStack(spacing: 10) {
            Text("Aucun compteur.")
                .font(StyleBook.Editorial.arrival.font(28))
            Text("Every second counts.")
                .font(StyleBook.Didone.motto.font(9))
                .tracking(StyleBook.Didone.motto.tracking(9))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
