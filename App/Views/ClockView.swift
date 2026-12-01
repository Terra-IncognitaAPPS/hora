import HoraCore
import SwiftData
import SwiftUI
#if os(macOS)
import AppKit
#endif

/// La pendule : un seul compteur, en très grand, les secondes qui défilent, l'écran qui reste allumé.
struct ClockFace: View {
    let snapshot: CountdownSnapshot
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let colors = StylePalette.colors(for: snapshot, scheme: scheme)
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            GeometryReader { geo in
                // Marges généreuses : une pendule n'est jamais pleine non plus.
                let margin = min(geo.size.width, geo.size.height) * 0.09
                CountdownFace(content: FaceContentBuilder.make(snapshot, at: timeline.date, rendering: .app),
                              family: .fill, colors: colors)
                    .padding(margin)
                    .environment(\.faceOuterMargins, EdgeInsets(top: margin, leading: margin, bottom: margin, trailing: margin))
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
        }
        .background(colors.background)
    }
}

#if os(iOS)
struct ClockView: View {
    let countdownID: UUID
    @Environment(\.dismiss) private var dismiss
    @Query private var countdowns: [Countdown]
    @State private var showsChrome = false

    init(countdownID: UUID) {
        self.countdownID = countdownID
        _countdowns = Query(filter: #Predicate<Countdown> { $0.id == countdownID })
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if let countdown = countdowns.first {
                ClockFace(snapshot: countdown.snapshot)
                    .ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea()
            }
            if showsChrome {
                Button("Fermer") { dismiss() }
                    .font(.callout)
                    .padding(20)
                    .transition(.opacity)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(.easeInOut(duration: 0.2)) { showsChrome.toggle() } }
        .statusBarHidden(!showsChrome)
        .persistentSystemOverlays(.hidden)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
#endif

#if os(macOS)
/// La pendule du Mac : une fenêtre, en option flottante et discrète au-dessus des autres.
struct ClockWindow: View {
    let countdownID: UUID?
    @Query private var countdowns: [Countdown]
    @AppStorage("hora.clock.floating") private var floating = false
    @State private var window: NSWindow?
    @State private var activity: NSObjectProtocol?

    init(countdownID: UUID?) {
        self.countdownID = countdownID
        let id = countdownID ?? UUID()
        _countdowns = Query(filter: #Predicate<Countdown> { $0.id == id })
    }

    var body: some View {
        Group {
            if let countdown = countdowns.first {
                ClockFace(snapshot: countdown.snapshot)
            } else {
                Text("Compteur introuvable.").frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        .frame(minWidth: 280, minHeight: 140)
        .background(WindowAccessor(window: $window))
        .onChange(of: window) { _, _ in applyLevel() }
        .onChange(of: floating) { _, _ in applyLevel() }
        .contextMenu {
            Toggle("Flotter au-dessus des fenêtres", isOn: $floating)
        }
        .toolbar {
            ToolbarItem {
                Toggle(isOn: $floating) { Text("Flottante") }
                    .help("Garder la pendule au-dessus des autres fenêtres")
            }
        }
        .onAppear {
            // L'écran ne s'éteint pas tant que la pendule est ouverte.
            activity = ProcessInfo.processInfo.beginActivity(options: [.idleDisplaySleepDisabled, .userInitiated],
                                                             reason: "Pendule Hora")
        }
        .onDisappear {
            if let activity { ProcessInfo.processInfo.endActivity(activity) }
        }
    }

    private func applyLevel() {
        guard let window else { return }
        window.level = floating ? .floating : .normal
        window.collectionBehavior = floating ? [.canJoinAllSpaces, .fullScreenAuxiliary] : [.fullScreenPrimary]
        window.isMovableByWindowBackground = true
        window.titlebarAppearsTransparent = true
    }
}

/// Donne accès à la `NSWindow` qui héberge une vue SwiftUI.
struct WindowAccessor: NSViewRepresentable {
    @Binding var window: NSWindow?

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async { window = view.window }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        if nsView.window !== window {
            DispatchQueue.main.async { window = nsView.window }
        }
    }
}
#endif
