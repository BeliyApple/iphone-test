import XCTest
import UIKit

/// Запускается отдельно, после `simctl ui <id> appearance dark`.
final class DarkTests: XCTestCase {
    override func setUp() { continueAfterFailure = true }

    func testDarkShots() { Tour.run(self, "dark") }

    func testDarkTheme() {
        let app = launchApp()
        assertDark("Список")
        button(app, "Купить молоко").tap()
        assertDark("Внутренний экран")
        goBack(app)
        openTab(app, "Настройки")
        assertDark("Настройки")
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
