import XCTest
import UIKit

/// Проверки обещаний скилла. На приложении «до» большинство должно падать.
final class Checks: XCTestCase {
    override func setUp() {
        continueAfterFailure = true
        XCUIDevice.shared.appearance = .light
    }

    override func tearDown() {
        XCUIDevice.shared.appearance = .light
    }

    func testTabsAreSystemAndKeepPlace() {
        let app = launchApp()
        XCTAssertTrue(app.tabBars.firstMatch.exists, "Нет системного нижнего меню")
        button(app, "Купить молоко").tap()
        openTab(app, "Настройки")
        openTab(app, "Дела")
        XCTAssertTrue(text(app, "Срок: сегодня").waitForExistence(timeout: 3),
                      "Вкладка не помнит открытый экран")
    }

    func testSwipeBack() {
        let app = launchApp()
        button(app, "Купить молоко").tap()
        XCTAssertTrue(text(app, "Срок: сегодня").waitForExistence(timeout: 3))
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.0, dy: 0.5))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: end)
        XCTAssertTrue(button(app, "Добавить").waitForExistence(timeout: 3), "Свайп назад не работает")
        XCTAssertFalse(text(app, "Срок: сегодня").exists, "Остались на внутреннем экране")
    }

    func testAddOpensFromBottom() {
        let app = launchApp()
        button(app, "Добавить").tap()
        let title = text(app, "Что добавить?")
        XCTAssertTrue(title.waitForExistence(timeout: 3))
        Thread.sleep(forTimeInterval: 1)
        let screen = app.windows.firstMatch.frame.height
        XCTAssertGreaterThan(title.frame.minY, screen * 0.42, "Окно не снизу")
        button(app, "Задачу").tap()
        XCTAssertTrue(button(app, "Новая задача").waitForExistence(timeout: 3), "Задача не добавилась")
    }

    func testEraseStillAsksAndErases() {
        let app = launchApp()
        openTab(app, "Настройки")
        button(app, "Стереть всё").tap()
        XCTAssertTrue(text(app, "Стереть все дела?").waitForExistence(timeout: 3))
        XCTAssertTrue(app.alerts.firstMatch.exists, "Предупреждение не системное")
        app.buttons["Стереть"].firstMatch.tap()
        openTab(app, "Дела")
        XCTAssertFalse(button(app, "Купить молоко").exists, "Дела не стёрлись")
    }

    func testSettingsAreSystemSwitches() {
        let app = launchApp()
        openTab(app, "Настройки")
        let toggle = app.switches["Напоминания"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 3), "Нет системного переключателя")
        guard toggle.exists else { return }
        let before = toggle.value as? String
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
        Thread.sleep(forTimeInterval: 1)
        XCTAssertNotEqual(toggle.value as? String, before, "Переключатель не переключается")
    }

    func testNoEmoji() {
        let app = launchApp()
        check(app)
        button(app, "Добавить").tap()
        check(app)
        button(app, "Отмена").tap()
        openTab(app, "Настройки")
        check(app)
    }

    private func check(_ app: XCUIApplication) {
        let labels = (app.staticTexts.allElementsBoundByIndex + app.buttons.allElementsBoundByIndex)
            .map { $0.label }
        for label in labels {
            let emoji = label.unicodeScalars.contains {
                $0.properties.isEmojiPresentation || $0.value == 0x2699 || $0.value == 0x1F5D1
            }
            XCTAssertFalse(emoji, "Эмодзи вместо значка: \(label)")
        }
    }

    func testDarkTheme() {
        XCUIDevice.shared.appearance = .dark
        let app = launchApp()
        assertDark("Список")
        button(app, "Купить молоко").tap()
        assertDark("Внутренний экран")
        goBack(app)
        openTab(app, "Настройки")
        assertDark("Настройки")
    }

    func testLargeText() {
        var app = launchApp()
        let normal = button(app, "Купить молоко").frame.height
        app.terminate()
        app = launchApp(largeText: true)
        let row = button(app, "Купить молоко")
        XCTAssertGreaterThan(row.frame.height, normal * 1.25, "Текст не увеличивается")
        XCTAssertTrue(button(app, "Добавить").isHittable, "«Добавить» недоступна")
        openTab(app, "Настройки")
        XCTAssertTrue(text(app, "Напоминания").exists
                      || app.switches["Напоминания"].exists, "Настройки пропали")
        XCTAssertTrue(button(app, "Стереть всё").exists, "«Стереть всё» недоступна")
    }

    private func assertDark(_ screen: String) {
        Thread.sleep(forTimeInterval: 1)
        let brightness = meanBrightness(XCUIScreen.main.screenshot().image)
        XCTAssertLessThan(brightness, 0.35, "\(screen): в тёмной теме экран светлый (\(brightness))")
    }

    private func meanBrightness(_ image: UIImage) -> Double {
        let side = 32
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        guard let cg = image.cgImage,
              let context = CGContext(data: &pixels, width: side, height: side,
                                      bitsPerComponent: 8, bytesPerRow: side * 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return 1 }
        context.draw(cg, in: CGRect(x: 0, y: 0, width: side, height: side))
        var sum = 0.0
        for i in stride(from: 0, to: pixels.count, by: 4) {
            sum += (Double(pixels[i]) + Double(pixels[i + 1]) + Double(pixels[i + 2])) / 3
        }
        return sum / Double(side * side) / 255
    }
}
