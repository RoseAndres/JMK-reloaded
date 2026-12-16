import CoreGraphics
import XCTest
@testable import JoyMapKitCore

final class ClickCounterTests: XCTestCase {
    private let interval = 0.5
    private let spot = CGPoint(x: 100, y: 100)

    /// Presses and releases `button` at each time, returning the count of every press and release.
    private func clicks(
        _ counter: inout ClickCounter, at times: [TimeInterval],
        button: CGMouseButton = .left, position: CGPoint? = nil
    ) -> [Int] {
        times.flatMap { t in
            [counter.count(button: button, down: true, at: position ?? spot, time: t, interval: interval),
             counter.count(button: button, down: false, at: position ?? spot, time: t + 0.05, interval: interval)]
        }
    }

    func testQuickClicksCountUpToQuadruple() {
        var counter = ClickCounter()
        XCTAssertEqual(clicks(&counter, at: [0, 0.3, 0.6, 0.9]), [1, 1, 2, 2, 3, 3, 4, 4])
    }

    func testSlowClicksAreSingles() {
        var counter = ClickCounter()
        XCTAssertEqual(clicks(&counter, at: [0, 0.6, 1.2]), [1, 1, 1, 1, 1, 1])
    }

    func testAPauseStartsANewSeries() {
        var counter = ClickCounter()
        XCTAssertEqual(clicks(&counter, at: [0, 0.3, 2.0, 2.3]), [1, 1, 2, 2, 1, 1, 2, 2])
    }

    func testMovingTheCursorStartsANewSeries() {
        var counter = ClickCounter()
        _ = clicks(&counter, at: [0])
        XCTAssertEqual(clicks(&counter, at: [0.3], position: CGPoint(x: 103, y: 103)), [2, 2], "small moves are fine")
        XCTAssertEqual(clicks(&counter, at: [0.6], position: CGPoint(x: 140, y: 100)), [1, 1])
    }

    func testDifferentButtonsDontCombine() {
        var counter = ClickCounter()
        _ = clicks(&counter, at: [0])
        XCTAssertEqual(clicks(&counter, at: [0.3], button: .right), [1, 1])
        XCTAssertEqual(clicks(&counter, at: [0.6], button: .right), [2, 2])
    }

    func testAReleaseWithoutAPressIsASingleClick() {
        var counter = ClickCounter()
        XCTAssertEqual(counter.count(button: .left, down: false, at: spot, time: 0, interval: interval), 1)
    }
}
