import HoraCore
import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(Router.self) private var router
    #if os(macOS)
    @Environment(\.openWindow) private var openWindow
    #endif

    @Query(sort: [SortDescriptor(\Countdown.sortIndex), SortDescriptor(\Countdown.targetDate)])
    private var countdowns: [Countdown]

    @State private var showArrived = false
    @State private var showSettings = false
    @State private var showCalendar = false

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.path) {
            CountdownListView(countdowns: countdowns)
                .navigationTitle("Hora")
                .navigationDestination(for: Countdown.self) { countdown in
                    WorkshopView(countdown: countdown)
                }
                .toolbar { toolbar }
        }
        .tint(.primary)
        .task { HoraData.prepare(context) }
        // Toute modification, locale ou venue d'iCloud, est publiée pour les widgets.
        .onChange(of: countdowns.map(\.snapshot), initial: true) { _, snapshots in
            SnapshotPublisher.publish(snapshots: snapshots)
            HoraShortcuts.updateAppShortcutParameters()
        }
        .onOpenURL { url in
            router.handle(url)
            #if os(macOS)
            if let id = router.clockCountdownID {
                openWindow(id: "clock", value: id)
                router.clockCountdownID = nil
            }
            #endif
        }
        .sheet(isPresented: $showArrived) {
            NavigationStack { ArrivedView() }
        }
        .sheet(isPresented: $showCalendar) {
            CalendarImportView { event in create(from: event) }
        }
        #if os(iOS)
        .sheet(isPresented: $showSettings) {
            NavigationStack { SettingsView() }
        }
        .fullScreenCover(item: clockBinding) { item in
            ClockView(countdownID: item.id)
        }
        #endif
        .sheet(item: posterBinding) { item in
            NavigationStack { PosterView(countdownID: item.id) }
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Menu {
                Button("Nouveau compteur") { create() }
                Button("Depuis le calendrier…") { showCalendar = true }
            } label: {
                Label("Nouveau", systemImage: "plus")
            } primaryAction: {
                create()
            }
        }
        ToolbarItem(placement: .secondaryAction) {
            Button("Ce qui est arrivé") { showArrived = true }
        }
        #if os(iOS)
        ToolbarItem(placement: .secondaryAction) {
            Button("Réglages") { showSettings = true }
        }
        #endif
    }

    private var clockBinding: Binding<IdentifiedUUID?> {
        Binding(get: { router.clockCountdownID.map(IdentifiedUUID.init) },
                set: { router.clockCountdownID = $0?.id })
    }

    private var posterBinding: Binding<IdentifiedUUID?> {
        Binding(get: { router.posterCountdownID.map(IdentifiedUUID.init) },
                set: { router.posterCountdownID = $0?.id })
    }

    /// Crée un compteur aux réglages par défaut et ouvre l'atelier.
    private func create(motto: String = "Every Second Counts", target: Date? = nil,
                        timeZone: TimeZone = .current, eventID: String? = nil) {
        let prefs = HoraData.preferences(context)
        let countdown = Countdown(motto: motto,
                                  targetDate: target ?? Date().addingTimeInterval(30 * 86_400),
                                  timeZoneID: timeZone.identifier,
                                  style: prefs.defaultStyle,
                                  tone: prefs.defaultTone,
                                  sortIndex: (countdowns.map(\.sortIndex).max() ?? 0) + 1)
        countdown.calendarEventID = eventID
        context.insert(countdown)
        try? context.save()
        router.path.append(countdown)
    }

    private func create(from event: CalendarEventChoice) {
        create(motto: event.title, target: event.start, timeZone: event.timeZone, eventID: event.id)
    }
}

struct IdentifiedUUID: Identifiable, Hashable {
    let id: UUID
}
