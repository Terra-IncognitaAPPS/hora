import EventKit
import SwiftUI

/// Un événement de calendrier choisi pour devenir un compteur.
struct CalendarEventChoice: Identifiable, Hashable {
    let id: String
    let title: String
    let start: Date
    let timeZone: TimeZone
    let calendarTitle: String
}

/// Créer un compteur depuis le calendrier (EventKit, lecture seule).
struct CalendarImportView: View {
    let onPick: (CalendarEventChoice) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var events: [CalendarEventChoice] = []
    @State private var state: LoadState = .loading
    @State private var query = ""

    enum LoadState { case loading, denied, ready }

    var body: some View {
        NavigationStack {
            Group {
                switch state {
                case .loading:
                    ProgressView()
                case .denied:
                    ContentUnavailableView("Accès au calendrier refusé",
                                           systemImage: "calendar",
                                           description: Text("Hora lit le calendrier sans jamais le modifier. Autorise l'accès dans les Réglages du système."))
                case .ready:
                    List(filtered) { event in
                        Button {
                            onPick(event)
                            dismiss()
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(event.title).foregroundStyle(.primary)
                                Text("\(event.start.formatted(date: .complete, time: .shortened)) · \(event.calendarTitle)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .searchable(text: $query, prompt: "Rechercher un événement")
                    .overlay {
                        if events.isEmpty {
                            ContentUnavailableView("Aucun événement à venir", systemImage: "calendar")
                        }
                    }
                }
            }
            .navigationTitle("Depuis le calendrier")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annuler") { dismiss() } }
            }
        }
        #if os(macOS)
        .frame(minWidth: 460, minHeight: 520)
        #endif
        .task { await load() }
    }

    private var filtered: [CalendarEventChoice] {
        guard !query.isEmpty else { return events }
        return events.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    private func load() async {
        let store = EKEventStore()
        let granted = (try? await store.requestFullAccessToEvents()) ?? false
        guard granted else {
            state = .denied
            return
        }
        let start = Date()
        let end = Calendar.current.date(byAdding: .year, value: 2, to: start) ?? start.addingTimeInterval(2 * 365 * 86_400)
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        events = store.events(matching: predicate)
            .filter { !$0.isAllDay || $0.startDate > start }
            .sorted { $0.startDate < $1.startDate }
            .prefix(300)
            .map { event in
                CalendarEventChoice(id: event.eventIdentifier ?? UUID().uuidString,
                                    title: event.title ?? "Sans titre",
                                    start: event.startDate,
                                    timeZone: event.timeZone ?? .current,
                                    calendarTitle: event.calendar?.title ?? "")
            }
        state = .ready
    }
}
