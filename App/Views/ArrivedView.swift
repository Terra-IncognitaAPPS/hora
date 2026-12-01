import HoraCore
import SwiftData
import SwiftUI

/// « Ce qui est arrivé » : la mémoire typographique des échéances franchies.
struct ArrivedView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var scheme

    @Query(sort: \Countdown.targetDate, order: .reverse) private var countdowns: [Countdown]

    private var arrived: [Countdown] {
        countdowns.filter { $0.hasArrived() }
    }

    var body: some View {
        List {
            if arrived.isEmpty {
                Text("Rien n'est encore arrivé.")
                    .font(StyleBook.Editorial.arrival.font(20))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 60)
                    .listRowSeparator(.hidden)
            }
            ForEach(arrived) { countdown in
                ArrivedRow(snapshot: countdown.snapshot)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }
            .onDelete { offsets in
                for index in offsets { context.delete(arrived[index]) }
                try? context.save()
            }
        }
        .listStyle(.plain)
        .navigationTitle("Ce qui est arrivé")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) { Button("OK") { dismiss() } }
        }
        #if os(macOS)
        .frame(minWidth: 420, minHeight: 480)
        #endif
    }
}

/// Une échéance franchie : sa devise et sa date, dans son propre style.
struct ArrivedRow: View {
    let snapshot: CountdownSnapshot
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let colors = StylePalette.colors(for: snapshot, scheme: scheme)
        let content = FaceContentBuilder.make(snapshot, at: Date(), rendering: .app)
        let mottoSpec = specs.0
        let dateSpec = specs.1
        let title = content.motto.isEmpty ? content.arrivalPhrase : content.motto
        let titleSize: CGFloat = snapshot.style == .signal ? 30 : (mottoSpec.uppercase ? 14 : 26)
        VStack(alignment: alignment, spacing: 8) {
            Text(mottoSpec.cased(title))
                .font(mottoSpec.font(titleSize))
                .tracking(mottoSpec.tracking(titleSize))
                .foregroundStyle(colors.ink)
            Text(dateSpec.cased(content.arrivalDateWithTime))
                .font(dateSpec.font(13))
                .tracking(dateSpec.tracking(13))
                .foregroundStyle(colors.ink.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
        .padding(24)
        .background(colors.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var alignment: HorizontalAlignment {
        snapshot.style == .didone || snapshot.style == .editorial ? .center : .leading
    }

    private var specs: (TypeSpec, TypeSpec) {
        switch snapshot.style {
        case .manifeste, .motamot: (StyleBook.Manifeste.unit, StyleBook.Manifeste.unit)
        case .contour: (StyleBook.Contour.number, StyleBook.Contour.timer)
        case .defonce: (StyleBook.Defonce.number, StyleBook.Defonce.timer)
        case .debord: (StyleBook.Debord.number, StyleBook.Debord.timer)
        case .affiche: (StyleBook.Affiche.unit, StyleBook.Affiche.date)
        case .signal: (StyleBook.Signal.motto, StyleBook.Signal.date)
        case .large: (StyleBook.Large.arrival, StyleBook.Large.date)
        case .didone: (StyleBook.Didone.arrival, StyleBook.Didone.date)
        case .grotesque: (StyleBook.Grotesque.arrival, StyleBook.Grotesque.date)
        case .machine: (StyleBook.Machine.motto, StyleBook.Machine.date)
        case .editorial: (StyleBook.Editorial.arrival, StyleBook.Editorial.date)
        }
    }
}
