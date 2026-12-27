import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @State private var askErase = false

    var body: some View {
        NavigationStack {
            Form {
                Section("УВЕДОМЛЕНИЯ") {
                    Toggle(isOn: $store.reminders) { Label("Напоминания", systemImage: "bell") }
                    Toggle(isOn: $store.sound) { Label("Звук", systemImage: "speaker.wave.2") }
                }
                Section("ДАННЫЕ") {
                    Button(role: .destructive) {
                        askErase = true
                    } label: {
                        Label("Стереть всё", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Настройки")
            .alert("Стереть все дела?", isPresented: $askErase) {
                Button("Стереть", role: .destructive) { store.items = [] }
                Button("Отмена", role: .cancel) {}
            }
        }
    }
}
