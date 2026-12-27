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
                        .font(.system(size: 17, weight: .semibold))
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
                .font(.system(size: 20, weight: .bold))
            Button { add("Новая задача", shopping: false) } label: {
                Label("Задачу", systemImage: "note.text")
            }
            Button { add("Новая покупка", shopping: true) } label: {
                Label("Покупку", systemImage: "cart")
            }
            Button("Отмена") { showAdd = false }
                .foregroundColor(.gray)
        }
        .font(.system(size: 17))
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
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.black)
            Text("Срок: сегодня")
                .font(.system(size: 17))
                .foregroundColor(.black)
            Button { done.toggle() } label: {
                if done {
                    Label("Выполнено", systemImage: "checkmark.circle.fill")
                } else {
                    Text("Отметить выполненным")
                }
            }
            .font(.system(size: 17))
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
    }
}
