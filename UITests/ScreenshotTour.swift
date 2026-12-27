import XCTest

/// Одинаковый обход «до» и «после»: только снимает экраны.
final class ScreenshotTour: XCTestCase {
    override func tearDown() {
        XCUIDevice.shared.appearance = .light
    }

    func testLight() { tour("light") }

    func testDark() {
        XCUIDevice.shared.appearance = .dark
        tour("dark")
    }

    func testLargeText() { tour("large", largeText: true) }

    private func tour(_ prefix: String, largeText: Bool = false) {
        let app = launchApp(largeText: largeText)
        shot("\(prefix)-1-home")
        button(app, "Купить молоко").tap()
        shot("\(prefix)-2-detail")
        goBack(app)
        button(app, "Добавить").tap()
        shot("\(prefix)-3-add")
        button(app, "Отмена").tap()
        openTab(app, "Настройки")
        shot("\(prefix)-4-settings")
        button(app, "Стереть всё").tap()
        shot("\(prefix)-5-erase")
    }
}
