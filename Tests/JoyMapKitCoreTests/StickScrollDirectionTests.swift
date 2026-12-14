import XCTest
@testable import JoyMapKitCore

final class StickScrollDirectionTests: XCTestCase {
    func testDefaultDirectionIsUnchanged() {
        let delta = AnalogHandler.scrollDelta(x: 0.5, y: 1.0, speed: 5, reversed: false)
        XCTAssertEqual(delta.dx, 2.5)
        XCTAssertEqual(delta.dy, -5)
    }

    func testReverseFlipsBothAxes() {
        let delta = AnalogHandler.scrollDelta(x: 0.5, y: 1.0, speed: 5, reversed: true)
        XCTAssertEqual(delta.dx, -2.5)
        XCTAssertEqual(delta.dy, 5)
    }

    func testReverseScrollDecodesAndDefaultsToOff() throws {
        let base = #"{"mode":"scroll","deadzone":0.15,"outerDeadzone":0.95,"responseCurve":{"type":"linear"},"sensitivity":1"#
        let plain = try JSONDecoder().decode(StickConfig.self, from: Data((base + "}").utf8))
        XCTAssertNil(plain.reverseScroll)
        let reversed = try JSONDecoder().decode(StickConfig.self, from: Data((base + #","reverseScroll":true}"#).utf8))
        XCTAssertEqual(reversed.reverseScroll, true)
        let roundTrip = try JSONDecoder().decode(StickConfig.self, from: JSONEncoder().encode(reversed))
        XCTAssertEqual(roundTrip, reversed)
    }
}
