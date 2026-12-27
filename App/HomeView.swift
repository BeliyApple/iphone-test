import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: Store
    @State private var selected: Item?
    @State private var showAdd = false

    var body: some View {
        ZStack {
            if let item = selected {
                DetailView(item: item) { selected = nil }
            } else {
                list
            }
            if showAdd { addDialog }
        }
    }

    private var list: some View {
        VStack(spacing: 12) {
            Text("Дела")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
            ScrollView {
                ForEach(store.items) { item in
                    Button {
                        selected = item
                    } label: {
                        HStack {
                            Text(item.isShopping ? "🛒" : "📝")
                            Text(item.title).foregroundColor(.black)
                            Spacer()
                        }
                        .font(.system(size: 17))
                        .padding()
                        .background(Color(white: 0.95))
                        .cornerRadius(12)
                    }
                }
            }
            Button {
                showAdd = true
            } label: {
                Text("➕ Добавить")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white)
    }

    // Самодельное окно посередине экрана
    private var addDialog: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Что добавить?")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                Button("📝 Задачу") { add("Новая задача", shopping: false) }
                Button("🛒 Покупку") { add("Новая покупка", shopping: true) }
                Button("Отмена") { showAdd = false }
                    .foregroundColor(.gray)
            }
            .font(.system(size: 17))
            .padding(24)
            .frame(width: 260)
            .background(Color.white)
            .cornerRadius(16)
        }
    }

    private func add(_ title: String, shopping: Bool) {
        store.items.append(Item(title: title, isShopping: shopping))
        showAdd = false
    }
}

struct DetailView: View {
    let item: Item
    let onBack: () -> Void
    @State private var done = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Самодельная кнопка «Назад» с рамкой
            Button(action: onBack) {
                Text("‹ Назад")
                    .font(.system(size: 16))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.blue, lineWidth: 2))
            }
            Text(item.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.black)
            Text("Срок: сегодня")
                .font(.system(size: 17))
                .foregroundColor(.black)
            Button(done ? "✅ Выполнено" : "Отметить выполненным") { done.toggle() }
                .font(.system(size: 17))
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
    }
}
