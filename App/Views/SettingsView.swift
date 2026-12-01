import HoraCore
import SwiftData
import SwiftUI

/// Réglages : ton et style par défaut, bibliothèque de devises.
struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Motto.sortIndex) private var mottos: [Motto]
    @Query(sort: \Preferences.createdAt) private var preferences: [Preferences]
    @State private var newMotto = ""

    var body: some View {
        Form {
            if let prefs = preferences.first {
                PreferencesSection(prefs: prefs)
            }

            Section {
                ForEach(mottos) { motto in
                    MottoRow(motto: motto)
                }
                .onDelete { offsets in
                    for index in offsets { context.delete(mottos[index]) }
                    try? context.save()
                }
                .onMove(perform: move)
                HStack {
                    TextField("Nouvelle devise", text: $newMotto)
                        .onSubmit(add)
                    Button("Ajouter", action: add)
                        .disabled(newMotto.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            } header: {
                Text("Bibliothèque de devises")
            } footer: {
                Text("Proposées à la création d'un compteur. Toutes modifiables.")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Réglages")
        #if os(iOS)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
            ToolbarItem(placement: .confirmationAction) { Button("OK") { dismiss() } }
        }
        #endif
        .task { HoraData.prepare(context) }
    }

    private func add() {
        let text = newMotto.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        let language = Locale.current.language.languageCode?.identifier ?? "fr"
        context.insert(Motto(text: text, language: language, sortIndex: (mottos.last?.sortIndex ?? 0) + 1))
        try? context.save()
        newMotto = ""
    }

    private func move(from source: IndexSet, to destination: Int) {
        var ordered = mottos
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, motto) in ordered.enumerated() { motto.sortIndex = Double(index) }
        try? context.save()
    }
}

private struct PreferencesSection: View {
    @Bindable var prefs: Preferences

    var body: some View {
        Section("Par défaut") {
            Picker("Style", selection: $prefs.defaultStyle) {
                ForEach(StyleID.allCases) { Text($0.displayName).tag($0) }
            }
            Picker("Ton", selection: $prefs.defaultTone) {
                ForEach(Tone.allCases) { Text($0.displayName).tag($0) }
            }
        }
    }
}

private struct MottoRow: View {
    @Bindable var motto: Motto
    var body: some View {
        TextField("Devise", text: $motto.text)
    }
}
