import XCTest

/// Одинаковый обход «до» и «после»: только снимает экраны.
final class ScreenshotTour: XCTestCase {
    func testLight() { Tour.run(self, "light") }

    func testLargeText() { Tour.run(self, "large", largeText: true) }

}

enum Tour {
    static func run(_ test: XCTestCase, _ prefix: String, largeText: Bool = false) {
        let app = test.launchApp(largeText: largeText)
        test.shot("\(prefix)-1-home")
        test.button(app, "Купить молоко").tap()
        test.shot("\(prefix)-2-detail")
        test.goBack(app)
        test.button(app, "Добавить").tap()
        test.shot("\(prefix)-3-add")
        test.button(app, "Отмена").tap()
        test.openTab(app, "Настройки")
        test.shot("\(prefix)-4-settings")
        test.button(app, "Стереть всё").tap()
        test.shot("\(prefix)-5-erase")
    }
}
