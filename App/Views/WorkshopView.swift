import HoraCore
import SwiftData
import SwiftUI

/// L'atelier : créer et régler un compteur en voyant le rendu en direct, dans chaque taille,
/// comme une épreuve d'imprimerie. Les épreuves montrent exactement ce que le widget affichera
/// (minuteur au format système `4:12:57`).
struct WorkshopView: View {
    @Bindable var countdown: Countdown

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(Router.self) private var router
    #if os(macOS)
    @Environment(\.openWindow) private var openWindow
    #endif

    @Query(sort: \Motto.sortIndex) private var mottos: [Motto]
    @State private var confirmDelete = false

    var body: some View {
        Form {
            Section {
                ProofSheet(snapshot: countdown.snapshot)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            Section("Devise") {
                TextField("Devise (facultative)", text: $countdown.motto, axis: .vertical)
                Menu("Choisir dans la bibliothèque") {
                    ForEach(mottos) { motto in
                        Button(motto.text) { countdown.motto = motto.text }
                    }
                }
            }

            Section("Date") {
                Picker("Sens", selection: $countdown.direction) {
                    ForEach(Direction.allCases) { Text($0.displayName).tag($0) }
                }
                .pickerStyle(.segmented)
                // La date se saisit en heure locale du fuseau du compteur.
                DatePicker(countdown.direction == .until ? "Jusqu'au" : "Depuis le",
                           selection: $countdown.targetDate,
                           displayedComponents: [.date, .hourAndMinute])
                    .environment(\.timeZone, countdown.timeZone)
                NavigationLink {
                    TimeZonePicker(selection: $countdown.timeZoneID)
                } label: {
                    LabeledContent("Fuseau horaire", value: TimeZonePicker.label(for: countdown.timeZoneID))
                }
            }

            Section("Composition") {
                Picker("Précision", selection: $countdown.precision) {
                    ForEach(Precision.allCases) { Text($0.displayName).tag($0) }
                }
                StylePicker(selection: $countdown.style, snapshot: countdown.snapshot)
            }

            Section {
                PalettePicker(countdown: countdown)
                if countdown.paletteID == PaletteLibrary.customID {
                    CustomColorsEditor(countdown: countdown)
                }
                Picker("Ton", selection: $countdown.tone) {
                    ForEach(Tone.allCases) { Text($0.displayName).tag($0) }
                }
                .pickerStyle(.segmented)
                .disabled(countdown.paletteID == PaletteLibrary.customID)
                Toggle("Accent sur la devise", isOn: $countdown.accentOn)
            } header: {
                Text("Couleurs")
            } footer: {
                Text(countdown.paletteID == PaletteLibrary.customID
                     ? "Couleurs libres : elles restent les mêmes en mode clair et en mode sombre."
                     : "Chaque palette a une version claire et une version sombre ; le ton choisit laquelle.")
            }

            Section {
                Button("Pendule") { openClock() }
                Button("Affiche") { router.posterCountdownID = countdown.id }
            }

            Section {
                Button("Supprimer ce compteur", role: .destructive) { confirmDelete = true }
            }
        }
        .formStyle(.grouped)
        .navigationTitle(countdown.motto.isEmpty ? "Atelier" : countdown.motto)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onDisappear { try? context.save() }
        .confirmationDialog("Supprimer ce compteur ?", isPresented: $confirmDelete) {
            Button("Supprimer", role: .destructive) {
                context.delete(countdown)
                try? context.save()
                dismiss()
            }
        }
    }

    private func openClock() {
        try? context.save()
        #if os(macOS)
        openWindow(id: "clock", value: countdown.id)
        #else
        router.clockCountdownID = countdown.id
        #endif
    }
}

/// Les épreuves : toutes les tailles de widget, en direct.
struct ProofSheet: View {
    let snapshot: CountdownSnapshot
    @Environment(\.colorScheme) private var scheme

    private var families: [FaceFamily] {
        #if os(macOS)
        [.small, .medium, .large, .extraLarge]
        #else
        [.small, .medium, .large]
        #endif
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let content = FaceContentBuilder.make(snapshot, at: timeline.date, rendering: .widgetPreview)
            let colors = StylePalette.colors(for: snapshot, scheme: scheme)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 20) {
                    ForEach(families) { family in
                        proof(family.title) {
                            ProofFrame(content: content, family: family, colors: colors,
                                       scale: family == .large || family == .extraLarge ? 0.7 : 1)
                        }
                    }
                    #if os(iOS)
                    proof("Écran verrouillé") {
                        LockScreenProof(content: content)
                    }
                    #endif
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
    }

    private func proof<V: View>(_ title: String, @ViewBuilder _ view: () -> V) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.caption2)
                .tracking(1.2)
                .foregroundStyle(.secondary)
            view()
        }
    }
}

/// L'écran verrouillé : rendu monochrome imposé par le système, sur un fond neutre.
struct LockScreenProof: View {
    let content: FaceContent

    var body: some View {
        let tinted = FaceColors(background: .clear, ink: .white, accent: .white, accentOn: false)
        VStack(spacing: 14) {
            CountdownFace(content: content, family: .inline, colors: tinted)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
            HStack(spacing: 12) {
                ProofFrame(content: content, family: .rectangular, colors: tinted)
                ProofFrame(content: content, family: .circular, colors: tinted)
            }
        }
        .padding(18)
        .frame(width: 320)
        .background(
            LinearGradient(colors: [Color(hex: 0x3A434C), Color(hex: 0x0D0F12)], startPoint: .top, endPoint: .bottom),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
    }
}

/// Le choix du style, par ses propres épreuves.
struct StylePicker: View {
    @Binding var selection: StyleID
    let snapshot: CountdownSnapshot
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Style")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(StyleID.allCases) { style in
                        Button {
                            selection = style
                        } label: {
                            VStack(spacing: 6) {
                                thumbnail(style)
                                Text(style.displayName)
                                    .font(.caption)
                                    .fontWeight(selection == style ? .semibold : .regular)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func thumbnail(_ style: StyleID) -> some View {
        var s = snapshot
        s.style = style
        let colors = StylePalette.colors(for: s, scheme: scheme)
        let content = FaceContentBuilder.make(s, at: Date(), rendering: .widgetPreview)
        return ProofFrame(content: content, family: .small, colors: colors, scale: 0.55)
            .overlay(
                RoundedRectangle(cornerRadius: 22 * 0.55, style: .continuous)
                    .strokeBorder(Color.primary.opacity(selection == style ? 0.9 : 0), lineWidth: 1.5)
            )
    }
}

/// Choix du fuseau horaire, avec recherche.
struct TimeZonePicker: View {
    @Binding var selection: String
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    static func label(for identifier: String) -> String {
        let tz = TimeZone(identifier: identifier) ?? .current
        let city = identifier.split(separator: "/").last.map { $0.replacingOccurrences(of: "_", with: " ") } ?? identifier
        return "\(city) (\(tz.abbreviation() ?? ""))"
    }

    private var identifiers: [String] {
        let all = TimeZone.knownTimeZoneIdentifiers
        guard !query.isEmpty else { return all }
        return all.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        List {
            Button("Fuseau de l'appareil (\(Self.label(for: TimeZone.current.identifier)))") {
                selection = TimeZone.current.identifier
                dismiss()
            }
            ForEach(identifiers, id: \.self) { id in
                Button {
                    selection = id
                    dismiss()
                } label: {
                    HStack {
                        Text(id.replacingOccurrences(of: "_", with: " "))
                        Spacer()
                        if id == selection { Image(systemName: "checkmark") }
                    }
                }
                .foregroundStyle(.primary)
            }
        }
        .searchable(text: $query, prompt: "Ville ou région")
        .navigationTitle("Fuseau horaire")
    }
}

/// Le choix des couleurs : la palette du style, une palette de la bibliothèque, ou des couleurs libres.
/// Chaque choix est montré par une épreuve dans le style du compteur.
struct PalettePicker: View {
    @Bindable var countdown: Countdown
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 12) {
                option(id: nil, title: "Du style")
                ForEach(PaletteLibrary.all) { palette in
                    option(id: palette.id, title: palette.name)
                }
                option(id: PaletteLibrary.customID, title: "Libres")
            }
            .padding(.vertical, 4)
        }
    }

    private func option(id: String?, title: String) -> some View {
        let selected = countdown.paletteID == id
        var snapshot = countdown.snapshot
        snapshot.paletteID = id
        if id == PaletteLibrary.customID && snapshot.customColors == nil {
            snapshot.customColors = currentColorsAsCustom()
        }
        let colors = StylePalette.colors(for: snapshot, scheme: scheme)
        let content = FaceContentBuilder.make(snapshot, at: Date(), rendering: .widgetPreview)
        return Button {
            if id == PaletteLibrary.customID && countdown.customColors == nil {
                // On part de ce qui est affiché, pour ajuster plutôt que tout recommencer.
                countdown.customColors = currentColorsAsCustom()
            }
            countdown.paletteID = id
        } label: {
            VStack(spacing: 6) {
                ProofFrame(content: content, family: .small, colors: colors, scale: 0.45)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22 * 0.45, style: .continuous)
                            .strokeBorder(Color.primary.opacity(selected ? 0.9 : 0.12), lineWidth: selected ? 1.5 : 0.5)
                    )
                Text(title)
                    .font(.caption)
                    .fontWeight(selected ? .semibold : .regular)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func currentColorsAsCustom() -> CustomColors {
        var snapshot = countdown.snapshot
        snapshot.customColors = nil
        if snapshot.paletteID == PaletteLibrary.customID { snapshot.paletteID = nil }
        let dark = countdown.tone == .dark || (countdown.tone == .system && scheme == .dark)
        let c = PaletteLibrary.resolve(style: snapshot.style, paletteID: snapshot.paletteID, custom: nil, dark: dark)
        return CustomColors(background: c.background, ink: c.ink, accent: c.accent)
    }
}

/// Les trois couleurs libres : fond, texte, accent. Avertit quand le texte devient difficile à lire.
struct CustomColorsEditor: View {
    @Bindable var countdown: Countdown

    var body: some View {
        let colors = countdown.customColors ?? CustomColors(background: 0xFFFFFF, ink: 0x000000, accent: 0xE5321E)
        ColorPicker("Fond", selection: binding(\.background, colors), supportsOpacity: false)
        ColorPicker("Texte", selection: binding(\.ink, colors), supportsOpacity: false)
        ColorPicker("Accent", selection: binding(\.accent, colors), supportsOpacity: false)
        if colors.contrast < 4.5 {
            Label("Contraste faible (\(colors.contrast.formatted(.number.precision(.fractionLength(1)))):1) : la devise sera difficile à lire.",
                  systemImage: "exclamationmark.triangle")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private func binding(_ keyPath: WritableKeyPath<CustomColors, Int>, _ current: CustomColors) -> Binding<Color> {
        Binding(
            get: { Color(hex: UInt32(current[keyPath: keyPath])) },
            set: { newValue in
                guard let hex = newValue.rgbHex else { return }
                var updated = countdown.customColors ?? current
                updated[keyPath: keyPath] = hex
                countdown.customColors = updated
            }
        )
    }
}

extension Color {
    /// La couleur en 0xRRGGBB (sRGB), pour la stocker dans iCloud.
    var rgbHex: Int? {
        #if os(iOS)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        #else
        guard let c = NSColor(self).usingColorSpace(.sRGB) else { return nil }
        let r = c.redComponent, g = c.greenComponent, b = c.blueComponent
        #endif
        func byte(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return (byte(r) << 16) | (byte(g) << 8) | byte(b)
    }
}
