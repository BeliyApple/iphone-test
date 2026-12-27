import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: Store
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                List(store.items) { item in
                    NavigationLink(value: item) {
                        Label {
                            Text(item.title)
                        } icon: {
                            Image(systemName: item.isShopping ? "cart" : "note.text")
                                .accessibilityLabel(item.isShopping ? "Покупка" : "Задача")
                        }
                    }
                }
                Button {
                    showAdd = true
                } label: {
                    Label("Добавить", systemImage: "plus")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding([.horizontal, .bottom])
            }
            .navigationTitle("Дела")
            .navigationDestination(for: Item.self) { DetailView(item: $0) }
            .sheet(isPresented: $showAdd) { addSheet }
        }
    }

    private var addSheet: some View {
        VStack(spacing: 16) {
            Text("Что добавить?")
                .font(.title3.bold())
            Button { add("Новая задача", shopping: false) } label: {
                Label("Задачу", systemImage: "note.text")
            }
            Button { add("Новая покупка", shopping: true) } label: {
                Label("Покупку", systemImage: "cart")
            }
            Button("Отмена") { showAdd = false }
                .foregroundColor(.gray)
        }
        .font(.body)
        .padding(24)
        .presentationDetents([.medium, .large])
    }

    private func add(_ title: String, shopping: Bool) {
        store.items.append(Item(title: title, isShopping: shopping))
        showAdd = false
    }
}

struct DetailView: View {
    let item: Item
    @State private var done = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(item.title)
                .font(.title.bold())
            Text("Срок: сегодня")
                .font(.body)
            Button { done.toggle() } label: {
                if done {
                    Label("Выполнено", systemImage: "checkmark.circle.fill")
                } else {
                    Text("Отметить выполненным")
                }
            }
            .font(.body)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
