import SwiftUI

// Самодельное нижнее меню с эмодзи
struct ContentView: View {
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            if tab == 0 {
                HomeView()
            } else {
                SettingsView()
            }
            Divider()
            HStack {
                tabButton(0, "🏠", "Дела")
                tabButton(1, "⚙️", "Настройки")
            }
            .padding(.top, 8)
        }
        .background(Color.white)
    }

    private func tabButton(_ index: Int, _ emoji: String, _ title: String) -> some View {
        Button {
            tab = index
        } label: {
            VStack(spacing: 2) {
                Text(emoji).font(.system(size: 22))
                Text(title).font(.system(size: 12))
            }
            .foregroundColor(tab == index ? .blue : .gray)
            .frame(maxWidth: .infinity)
        }
    }
}
