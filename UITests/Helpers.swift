import XCTest

extension XCTestCase {
    func launchApp(largeText: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ru)", "-AppleLocale", "ru_RU"]
        if largeText {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName",
                                    "UICTContentSizeCategoryAccessibilityXL"]
        }
        app.launch()
        return app
    }

    func button(_ app: XCUIApplication, _ text: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    func text(_ app: XCUIApplication, _ text: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    func openTab(_ app: XCUIApplication, _ name: String) {
        let system = app.tabBars.buttons[name]
        if system.exists { system.tap() } else { button(app, name).tap() }
    }

    func goBack(_ app: XCUIApplication) {
        let own = button(app, "‹ Назад")
        if own.exists { own.tap() } else { app.navigationBars.buttons.element(boundBy: 0).tap() }
    }

    func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 1)
        let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] ?? "/tmp/shots"
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let data = XCUIScreen.main.screenshot().pngRepresentation
        try? data.write(to: URL(fileURLWithPath: "\(dir)/\(name).png"))
    }
}
