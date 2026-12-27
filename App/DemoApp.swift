import SwiftUI

@main
struct DemoApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup { ContentView().environmentObject(store) }
    }
}

struct Item: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var isShopping: Bool
}

final class Store: ObservableObject {
    @Published var items = [
        Item(title: "Купить молоко", isShopping: true),
        Item(title: "Позвонить маме", isShopping: false),
        Item(title: "Оплатить интернет", isShopping: false)
    ]
    @Published var reminders = true
    @Published var sound = false
}
