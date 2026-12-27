import SwiftUI

// Самодельный список настроек
struct SettingsView: View {
    @EnvironmentObject var store: Store
    @State private var askErase = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Настройки")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                    header("УВЕДОМЛЕНИЯ")
                    row("🔔", "Напоминания", isOn: $store.reminders)
                    row("🔊", "Звук", isOn: $store.sound)
                    header("ДАННЫЕ")
                    Button {
                        askErase = true
                    } label: {
                        HStack {
                            Text("🗑 Стереть всё").foregroundColor(.red)
                            Spacer()
                        }
                        .font(.system(size: 17))
                        .padding()
                        .background(Color(white: 0.95))
                        .cornerRadius(10)
                    }
                }
                .padding()
            }
            if askErase { eraseDialog }
        }
        .background(Color.white)
    }

    private func header(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundColor(.gray)
            .padding(.top, 12)
    }

    private func row(_ emoji: String, _ title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(emoji)
            Text(title).foregroundColor(.black)
            Spacer()
            Button {
                isOn.wrappedValue.toggle()
            } label: {
                Capsule()
                    .fill(isOn.wrappedValue ? Color.green : Color(white: 0.8))
                    .frame(width: 50, height: 30)
                    .overlay(
                        Circle().fill(Color.white).padding(2),
                        alignment: isOn.wrappedValue ? .trailing : .leading
                    )
            }
            .accessibilityLabel(title)
        }
        .font(.system(size: 17))
        .padding()
        .background(Color(white: 0.95))
        .cornerRadius(10)
    }

    private var eraseDialog: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Стереть все дела?")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                Button("Стереть") {
                    store.items = []
                    askErase = false
                }
                .foregroundColor(.red)
                Button("Отмена") { askErase = false }
            }
            .font(.system(size: 17))
            .padding(24)
            .frame(width: 260)
            .background(Color.white)
            .cornerRadius(16)
        }
    }
}
