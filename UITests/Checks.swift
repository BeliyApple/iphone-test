import XCTest
import UIKit

/// Проверки обещаний скилла. На приложении «до» большинство должно падать.
final class Checks: XCTestCase {
    override func setUp() {
        continueAfterFailure = true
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

    func testLargeText() {
        var app = launchApp()
        let normal = button(app, "Купить молоко").frame.height
        button(app, "Добавить").tap()
        let sheetNormal = text(app, "Что добавить?").frame.height
        button(app, "Отмена").tap()
        button(app, "Купить молоко").tap()
        let detailNormal = text(app, "Срок: сегодня").frame.height
        app.terminate()
        app = launchApp(largeText: true)
        let row = button(app, "Купить молоко")
        XCTAssertGreaterThan(row.frame.height, normal * 1.25, "Текст не увеличивается")
        XCTAssertTrue(button(app, "Добавить").isHittable, "«Добавить» недоступна")
        button(app, "Добавить").tap()
        XCTAssertGreaterThan(text(app, "Что добавить?").frame.height, sheetNormal * 1.25, "Окно снизу: текст не увеличивается")
        button(app, "Отмена").tap()
        row.tap()
        XCTAssertGreaterThan(text(app, "Срок: сегодня").frame.height, detailNormal * 1.25, "Внутренний экран: текст не увеличивается")
        goBack(app)
        openTab(app, "Настройки")
        XCTAssertTrue(text(app, "Напоминания").exists
                      || app.switches["Напоминания"].exists, "Настройки пропали")
        XCTAssertTrue(button(app, "Стереть всё").exists, "«Стереть всё» недоступна")
    }
}
